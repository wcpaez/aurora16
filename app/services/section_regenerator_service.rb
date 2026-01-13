# frozen_string_literal: true

# Service for regenerating a single syllabus section with user context
# Uses the existing SyllabusGeneratorService prompts but adds user feedback
class SectionRegeneratorService
  attr_reader :section, :syllabus, :user_context, :previous_content

  def initialize(section, user_context: nil)
    @section = section
    @syllabus = section.syllabus
    @user_context = user_context.presence
    @previous_content = section.content
    setup_context
  end

  def regenerate
    return { success: false, error: "Esta sección no puede ser regenerada" } unless regenerable?

    @section.update!(status: :generating)

    # Weekly schedule has special broadcast handling
    if @section.section_type == "weekly_schedule"
      broadcast_weekly_schedule_generating
    else
      broadcast_section_update("Regenerando sección...")
    end

    content = generate_content
    @section.update!(
      content: content,
      status: :completed,
      generated_at: Time.current,
      edited_at: nil
    )

    # Weekly schedule broadcasts its own updates via the regenerator
    if @section.section_type == "weekly_schedule"
      broadcast_weekly_schedule_completed
    else
      broadcast_section_update
    end

    { success: true }
  rescue StandardError => e
    @section.update!(status: :error, error_message: e.message)
    if @section.section_type == "weekly_schedule"
      broadcast_weekly_schedule_error(e.message)
    else
      broadcast_section_error(e.message)
    end
    { success: false, error: e.message }
  end

  private

  def setup_context
    @teaching_assignment = @syllabus.teaching_assignment
    @course_offering = @teaching_assignment.course_offering
    @didactic_unit = @course_offering.didactic_unit
    @modular_certification = @didactic_unit.modular_certification
    @curriculum_plan = @didactic_unit.curriculum_plan
    @academic_program = @curriculum_plan.academic_program
    @academic_period = @course_offering.academic_period
  end

  def regenerable?
    # Only LLM-generated sections can be regenerated
    llm_sections = %w[summary weekly_schedule methodology resources evaluation evaluation_instruments bibliography]
    llm_sections.include?(@section.section_type)
  end

  def generate_content
    # Weekly schedule has special handling - regenerates weeks, not text content
    if @section.section_type == "weekly_schedule"
      regenerate_weekly_schedule
      return build_weekly_schedule_metadata
    end

    prompt = build_prompt_for_section
    call_llm(prompt)
  end

  def build_prompt_for_section
    base_prompt = case @section.section_type
    when "summary" then build_summary_prompt
    when "methodology" then build_methodology_prompt
    when "resources" then build_resources_prompt
    when "evaluation" then build_evaluation_prompt
    when "evaluation_instruments" then build_evaluation_instruments_prompt
    when "bibliography" then build_bibliography_prompt
    else
      raise "Tipo de sección no soportado para regeneración"
    end

    add_regeneration_context(base_prompt)
  end

  def add_regeneration_context(base_prompt)
    context_parts = [ base_prompt ]

    if @previous_content.present?
      context_parts << <<~CONTEXT

        CONTENIDO ANTERIOR (para referencia):
        #{@previous_content}
      CONTEXT
    end

    if @user_context.present?
      context_parts << <<~FEEDBACK

        INSTRUCCIONES ADICIONALES DEL DOCENTE:
        #{@user_context}

        Considera estas instrucciones al regenerar el contenido. El docente quiere ajustes específicos.
      FEEDBACK
    end

    context_parts.join("\n")
  end

  # Weekly schedule regeneration methods
  def regenerate_weekly_schedule
    # Delete existing weeks
    @syllabus.syllabus_weeks.destroy_all

    # Broadcast that we're regenerating
    broadcast_weekly_schedule_generating

    # Use the existing generator with user context support
    generator = SyllabusWeeklyScheduleRegenerator.new(@syllabus, user_context: @user_context)
    generator.generate
  end

  def build_weekly_schedule_metadata
    {
      total_weeks: 18,
      regular_weeks: 16,
      recovery_weeks: 2,
      start_date: @syllabus.start_date.to_s,
      end_date: @syllabus.end_date&.to_s,
      regenerated_at: Time.current.to_s
    }.to_json
  end

  def broadcast_weekly_schedule_generating
    Turbo::StreamsChannel.broadcast_replace_to(
      @syllabus,
      target: "syllabus_section_#{@section.id}",
      partial: "app/syllabus/weekly_schedule",
      locals: {
        section: @section,
        syllabus: @syllabus,
        weeks: []
      }
    )
  end

  # Prompts (simplified versions from SyllabusGeneratorService)
  def build_summary_prompt
    indicators_text = format_indicators_with_contents

    <<~PROMPT
      Actúa como un especialista en diseño curricular para Institutos de Educación Superior Tecnológicos del Perú.

      Redacta la SUMILLA de la Unidad Didáctica "#{@didactic_unit.name}", perteneciente al módulo formativo "#{@modular_certification.name}", del programa de estudios "#{@academic_program.name}".

      INDICADORES DE LOGRO Y CONTENIDOS:
      #{indicators_text}

      INSTRUCCIONES:
      - Usa EXCLUSIVAMENTE los indicadores y contenidos proporcionados.
      - Mantén carácter teórico-práctico.
      - Relaciona con el perfil del egresado.
      - Extensión: 1 a 2 párrafos en prosa académica.
      - Redacta en tercera persona.
      #{@syllabus.academic_approach.present? ? "\nEnfoque del docente: #{@syllabus.academic_approach}" : ""}

      Genera ÚNICAMENTE el texto de la sumilla, sin títulos.
    PROMPT
  end

  def build_methodology_prompt
    capacity_type = @didactic_unit.capacity_type_technical? ? "técnica" : "empleabilidad"

    <<~PROMPT
      Genera la metodología de enseñanza para:

      Curso: #{@didactic_unit.name}
      Tipo de capacidad: #{capacity_type}
      Horas teóricas: #{@didactic_unit.theoretical_hours || 0}
      Horas prácticas: #{@didactic_unit.practical_hours || 0}
      Modalidad: #{@course_offering.modality}

      Requisitos:
      - Metodología para sesiones teóricas y prácticas
      - Estrategias didácticas específicas
      - Técnicas de enseñanza-aprendizaje
      - Recursos didácticos
      - Español formal académico
    PROMPT
  end

  def build_resources_prompt
    <<~PROMPT
      Genera los ambientes y recursos para:

      Curso: #{@didactic_unit.name}
      Descripción: #{@didactic_unit.capacity_description}
      Modalidad: #{@course_offering.modality}

      Categorizar en: Espacios físicos, Equipamiento, Software, Materiales bibliográficos.
      Formato: Listas organizadas por categoría.
    PROMPT
  end

  def build_evaluation_prompt
    indicators_text = format_indicators

    <<~PROMPT
      Genera la estrategia de evaluación para:

      Curso: #{@didactic_unit.name}
      Duración: 18 semanas
      Indicadores:
      #{indicators_text}

      Incluir: criterios, pesos/porcentajes, evaluación formativa y sumativa, instrumentos sugeridos.
    PROMPT
  end

  def build_evaluation_instruments_prompt
    indicators_text = format_indicators

    <<~PROMPT
      Genera técnicas e instrumentos de evaluación para:

      Curso: #{@didactic_unit.name}
      Indicadores:
      #{indicators_text}

      Listar técnicas (observación, pruebas, proyectos) con instrumentos específicos (rúbricas, listas de cotejo).
    PROMPT
  end

  def build_bibliography_prompt
    <<~PROMPT
      Genera fuentes de información y bibliografía para:

      Curso: #{@didactic_unit.name}
      Programa: #{@academic_program.name}
      Descripción: #{@didactic_unit.capacity_description}

      Incluir: bibliografía básica, complementaria, recursos digitales.
      Formato APA, fuentes actualizadas.
    PROMPT
  end

  def format_indicators
    return "No hay indicadores definidos" if @didactic_unit.indicators.blank?

    @didactic_unit.indicators.map.with_index(1) do |indicator, index|
      description = indicator["description"] || indicator[:description]
      "#{index}. #{description}"
    end.join("\n")
  end

  def format_indicators_with_contents
    return "No hay indicadores definidos" if @didactic_unit.indicators.blank?

    @didactic_unit.indicators.map.with_index(1) do |indicator, index|
      description = indicator["description"] || indicator[:description]
      contents = indicator["contents"] || indicator[:contents]
      parts = [ "Indicador #{index}: #{description}" ]
      parts << "  Contenidos: #{contents}" if contents.present?
      parts.join("\n")
    end.join("\n\n")
  end

  def call_llm(prompt)
    chat = RubyLLM.chat(model: RubyLLM.config.default_model)
    response = chat.ask(prompt)
    response.content
  end

  def broadcast_section_update(status_message = nil)
    Turbo::StreamsChannel.broadcast_replace_to(
      @syllabus,
      target: "syllabus_section_#{@section.id}",
      partial: "app/syllabus/section",
      locals: { section: @section, course: @teaching_assignment, status_message: status_message }
    )
  end

  def broadcast_section_error(error_message)
    Turbo::StreamsChannel.broadcast_replace_to(
      @syllabus,
      target: "syllabus_section_#{@section.id}",
      partial: "app/syllabus/section",
      locals: { section: @section, course: @teaching_assignment, error_message: error_message }
    )
  end

  def broadcast_weekly_schedule_completed
    Turbo::StreamsChannel.broadcast_replace_to(
      @syllabus,
      target: "syllabus_section_#{@section.id}",
      partial: "app/syllabus/weekly_schedule",
      locals: {
        section: @section.reload,
        syllabus: @syllabus,
        weeks: @syllabus.syllabus_weeks.order(:week_number)
      }
    )
  end

  def broadcast_weekly_schedule_error(error_message)
    @section.update!(status: :error, error_message: error_message)
    Turbo::StreamsChannel.broadcast_replace_to(
      @syllabus,
      target: "syllabus_section_#{@section.id}",
      partial: "app/syllabus/weekly_schedule",
      locals: {
        section: @section,
        syllabus: @syllabus,
        weeks: []
      }
    )
  end
end
