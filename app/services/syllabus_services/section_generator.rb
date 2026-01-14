# frozen_string_literal: true

module SyllabusServices
  # Generates content for a single syllabus section
  # Used by both initial generation and regeneration
  class SectionGenerator
    SECTION_CONFIG = {
      general_info: { requires_llm: false, title: "Información General" },
      summary: { requires_llm: true, title: "Sumilla" },
      competency_unit: { requires_llm: false, title: "Unidad de Competencia del Módulo" },
      capabilities: { requires_llm: false, title: "Capacidades e Indicadores de Logro" },
      weekly_schedule: { requires_llm: true, title: "Organización de Actividades de Aprendizaje" },
      methodology: { requires_llm: true, title: "Metodología" },
      resources: { requires_llm: true, title: "Ambientes y Recursos" },
      evaluation: { requires_llm: false, title: "Evaluación" },
      evaluation_instruments: { requires_llm: false, title: "Técnicas e Instrumentos de Evaluación" },
      bibliography: { requires_llm: true, title: "Fuentes de Información / Bibliografías" }
    }.freeze

    attr_reader :section, :syllabus, :user_context, :previous_content

    def initialize(section, user_context: nil, previous_content: nil)
      @section = section
      @syllabus = section.syllabus
      @user_context = user_context.presence
      @previous_content = previous_content
      @prompts = Prompts.new(@syllabus)
      @broadcaster = Broadcaster.new(@syllabus)
      setup_context
    end

    def generate
      @section.update!(status: :generating)
      broadcast_generating

      content = generate_content
      @section.update!(
        content: content,
        status: :completed,
        generated_at: Time.current,
        edited_at: nil
      )

      broadcast_completed
      { success: true }
    rescue StandardError => e
      @section.update!(status: :error, error_message: e.message)
      broadcast_error(e.message)
      { success: false, error: e.message }
    end

    def self.title_for(section_type)
      SECTION_CONFIG[section_type.to_sym]&.dig(:title) || section_type.to_s.humanize
    end

    def self.requires_llm?(section_type)
      SECTION_CONFIG[section_type.to_sym]&.dig(:requires_llm) || false
    end

    def self.regenerable?(section_type)
      requires_llm?(section_type)
    end

    private

    def setup_context
      @teaching_assignment = @syllabus.teaching_assignment
      @didactic_unit = @teaching_assignment.course_offering.didactic_unit
      @modular_certification = @didactic_unit.modular_certification
    end

    def generate_content
      section_type = @section.section_type.to_sym
      config = SECTION_CONFIG[section_type]

      if config[:requires_llm]
        generate_with_llm(section_type)
      else
        generate_static(section_type)
      end
    end

    # ============================================
    # STATIC CONTENT GENERATION
    # ============================================

    def generate_static(section_type)
      case section_type
      when :general_info
        nil
      when :competency_unit
        generate_competency_unit
      when :capabilities
        generate_capabilities
      when :evaluation
        generate_evaluation
      when :evaluation_instruments
        generate_evaluation_instruments
      else
        ""
      end
    end

    def generate_competency_unit
      return "" if @modular_certification.blank?
      @modular_certification.competencies.presence || ""
    end

    def generate_capabilities
      capacity = @didactic_unit.capacity_description.presence || ""
      indicators = extract_indicator_descriptions
      { capacity_description: capacity, indicators: indicators }.to_json
    end

    def generate_evaluation
      indicator_count = @didactic_unit.indicators&.count || 16

      <<~MARKDOWN
        La escala de calificación es **vigesimal**, y el calificativo mínimo aprobatorio es **trece (13)**. En todos los casos la fracción 0.5 o más se considera como una unidad a favor del estudiante.

        El estudiante que en la evaluación de la Capacidad Terminal programada de la Unidad Didáctica obtenga nota desaprobatoria entre **diez (10) y doce (12)**, tiene derecho a participar en el proceso de recuperación programado por el docente.

        El estudiante que después de realizado el proceso de recuperación obtuviera nota menor a trece (13) en la capacidad terminal de la Unidad Didáctica **desaprueba la misma**, por tanto, repite la UD.

        El estudiante que acumulará inasistencias injustificadas en un porcentaje mayor al **30%** del total de horas programadas en la Unidad Didáctica, será **desaprobado automáticamente**, sin derecho a recuperación.

        La evaluación será permanente, será considerada de la siguiente manera:

        <p style="text-align: center;"><strong>Promedio Final = (IL1 + IL2 + IL3 + ... + ILN) / N</strong></p>

        **Leyenda:**
        - **IL** = Indicador de Logro
        - **N** = Número total de indicadores (#{indicator_count} indicadores)
      MARKDOWN
    end

    def generate_evaluation_instruments
      <<~MARKDOWN
        <table class="w-full border-collapse border border-neutral-300">
          <tr>
            <td class="border border-neutral-300 px-3 py-2 bg-neutral-100 font-bold">TÉCNICAS</td>
            <td class="border border-neutral-300 px-3 py-2 font-bold">OBSERVACIÓN</td>
            <td class="border border-neutral-300 px-3 py-2 font-bold">ANÁLISIS DE DESEMPEÑO</td>
            <td class="border border-neutral-300 px-3 py-2 font-bold">INTERROGATORIO</td>
          </tr>
          <tr>
            <td class="border border-neutral-300 px-3 py-2 bg-neutral-100 font-bold">INSTRUMENTOS</td>
            <td class="border border-neutral-300 px-3 py-2">Ficha de observación</td>
            <td class="border border-neutral-300 px-3 py-2"><ul class="list-disc list-inside m-0 p-0"><li>Rúbrica</li><li>Lista de cotejo</li></ul></td>
            <td class="border border-neutral-300 px-3 py-2"><ul class="list-disc list-inside m-0 p-0"><li>Prueba escrita</li><li>Prueba oral</li></ul></td>
          </tr>
        </table>
      MARKDOWN
    end

    def extract_indicator_descriptions
      return [] if @didactic_unit.indicators.blank?
      @didactic_unit.indicators.filter_map do |indicator|
        description = indicator["description"] || indicator[:description]
        description.presence
      end
    end

    # ============================================
    # LLM CONTENT GENERATION
    # ============================================

    def generate_with_llm(section_type)
      if section_type == :weekly_schedule
        generate_weekly_schedule
      else
        generate_text_section(section_type)
      end
    end

    def generate_text_section(section_type)
      base_prompt = @prompts.public_send(section_type)
      prompt = @prompts.with_context(base_prompt, user_context: @user_context, previous_content: @previous_content)
      LlmClient.ask(prompt)
    end

    def generate_weekly_schedule
      # Always clear existing weeks before regeneration
      @syllabus.syllabus_weeks.destroy_all

      generator = WeeklyScheduleGenerator.new(@syllabus, user_context: @user_context)
      generator.generate
    end

    # ============================================
    # BROADCASTS
    # ============================================

    def broadcast_generating
      title = SECTION_CONFIG[@section.section_type.to_sym]&.dig(:title) || @section.section_type
      message = @user_context.present? ? "Regenerando #{title}..." : "Generando #{title}..."

      if @section.section_type == "weekly_schedule"
        @broadcaster.weekly_schedule_generating(@section)
      else
        @broadcaster.section_generating(@section, message)
      end
    end

    def broadcast_completed
      if @section.section_type == "weekly_schedule"
        @broadcaster.weekly_schedule_completed(@section)
      else
        @broadcaster.section_completed(@section)
      end
    end

    def broadcast_error(error_message)
      @broadcaster.section_error(@section, error_message)
    end
  end
end
