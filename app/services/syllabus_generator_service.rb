# frozen_string_literal: true

# Service for generating AI-powered syllabuses
# Orchestrates the generation of all syllabus sections using LLM
class SyllabusGeneratorService
  # Section configuration with order and LLM requirements
  SECTIONS = [
    { type: :general_info, position: 1, requires_llm: false, title: "Información General" },
    { type: :summary, position: 2, requires_llm: true, title: "Sumilla" },
    { type: :competency_unit, position: 3, requires_llm: false, title: "Unidad de Competencia del Módulo" },
    { type: :capabilities, position: 4, requires_llm: false, title: "Capacidades e Indicadores de Logro" },
    { type: :weekly_schedule, position: 5, requires_llm: true, title: "Organización de Actividades de Aprendizaje" },
    { type: :methodology, position: 6, requires_llm: true, title: "Metodología" },
    { type: :resources, position: 7, requires_llm: true, title: "Ambientes y Recursos" },
    { type: :evaluation, position: 8, requires_llm: true, title: "Evaluación" },
    { type: :evaluation_instruments, position: 9, requires_llm: true, title: "Técnicas e Instrumentos de Evaluación" },
    { type: :bibliography, position: 10, requires_llm: true, title: "Fuentes de Información / Bibliografías" }
  ].freeze

  attr_reader :syllabus, :teaching_assignment, :didactic_unit, :modular_certification,
              :curriculum_plan, :academic_program, :course_offering, :academic_period

  def initialize(syllabus)
    @syllabus = syllabus
    @teaching_assignment = syllabus.teaching_assignment
    @course_offering = @teaching_assignment.course_offering
    @didactic_unit = @course_offering.didactic_unit
    @modular_certification = @didactic_unit.modular_certification
    @curriculum_plan = @didactic_unit.curriculum_plan
    @academic_program = @curriculum_plan.academic_program
    @academic_period = @course_offering.academic_period
    @start_time = nil
  end

  def generate
    @start_time = Time.current
    @syllabus.update!(status: :generating, llm_model: RubyLLM.config.default_model)
    create_section_placeholders
    broadcast_status("Iniciando generación del sílabo...", current_section: 0, total_sections: SECTIONS.size)

    SECTIONS.each_with_index do |section_config, index|
      broadcast_status(
        section_config[:title],
        current_section: index + 1,
        total_sections: SECTIONS.size
      )
      generate_section(section_config)
    end

    duration = (Time.current - @start_time).to_i
    @syllabus.update!(
      status: :completed,
      completed_at: Time.current,
      generation_duration_seconds: duration
    )
    @syllabus.reload
    broadcast_status("¡Sílabo generado exitosamente!")
  rescue StandardError => e
    @syllabus.update!(status: :failed)
    @syllabus.reload
    broadcast_status("Error en la generación: #{e.message}")
    raise
  end

  private

  # Creates placeholder sections for all section types
  def create_section_placeholders
    SECTIONS.each do |config|
      @syllabus.syllabus_sections.find_or_create_by!(section_type: config[:type]) do |section|
        section.position = config[:position]
        section.status = :pending
      end
    end
  end

  # Generates content for a single section
  def generate_section(config)
    section = @syllabus.syllabus_sections.find_by!(section_type: config[:type])
    section.update!(status: :generating)
    broadcast_section_update(section, "Generando #{config[:title]}...")

    content = if config[:requires_llm]
                generate_with_llm(config[:type])
    else
                generate_static_content(config[:type])
    end

    section.update!(
      content: content,
      status: :completed,
      generated_at: Time.current
    )
    broadcast_section_update(section)
  rescue StandardError => e
    section.update!(status: :error, error_message: e.message)
    broadcast_section_error(section, e.message)
  end

  # Generates static content (no LLM needed)
  def generate_static_content(section_type)
    case section_type
    when :general_info
      # General info is displayed directly from database relationships
      # No content needs to be stored - the view pulls data from course/teaching_assignment
      nil
    when :competency_unit
      # Competency unit comes directly from modular_certification.competencies
      generate_competency_unit_static
    when :capabilities
      # Capabilities and indicators come directly from didactic_unit
      generate_capabilities_static
    else
      ""
    end
  end

  # Generates content using LLM
  def generate_with_llm(section_type)
    case section_type
    when :summary
      generate_summary
    when :weekly_schedule
      generate_weekly_schedule
    when :methodology
      generate_methodology
    when :resources
      generate_resources
    when :evaluation
      generate_evaluation
    when :evaluation_instruments
      generate_evaluation_instruments
    when :bibliography
      generate_bibliography
    else
      ""
    end
  end

  # Formats teacher name from user record
  def format_teacher_name
    user = teaching_assignment.user
    if user.first_name.present? || user.last_name.present?
      "#{user.first_name} #{user.last_name}".strip
    else
      user.email.split("@").first.titleize
    end
  end

  # Section II: Sumilla (LLM generated)
  # Requirements: 6.1, 6.2, 6.3
  def generate_summary
    prompt = build_summary_prompt
    call_llm(prompt)
  end

  # Section III: Unidad de Competencia (Static - from modular_certification)
  # Requirements: 7.1, 7.2
  # Pulls competencies directly from the modular_certification record
  def generate_competency_unit_static
    return "" if modular_certification.blank?

    modular_certification.competencies.presence || ""
  end

  # Section IV: Capacidades e Indicadores (Static - from didactic_unit)
  # Requirements: 8.1, 8.2, 8.3
  # Stores capacity_description and indicators directly from didactic_unit
  def generate_capabilities_static
    capacity = didactic_unit.capacity_description.presence || ""
    indicators = format_indicators_descriptions

    # Store as JSON for structured display in view
    {
      capacity_description: capacity,
      indicators: indicators
    }.to_json
  end

  # Formats indicators descriptions as array of strings (only description field)
  def format_indicators_descriptions
    return [] if didactic_unit.indicators.blank?

    didactic_unit.indicators.filter_map do |indicator|
      description = indicator["description"] || indicator[:description]
      description.presence
    end
  end

  # Section V: Programación Semanal (delegated to WeeklyScheduleGenerator)
  # Requirements: 9.1, 9.2, 9.3, 9.4, 9.5
  def generate_weekly_schedule
    generator = Syllabus::WeeklyScheduleGenerator.new(@syllabus)
    generator.generate
  end

  # Section VI: Metodología (LLM generated)
  # Requirements: 10.1, 10.2
  def generate_methodology
    prompt = build_methodology_prompt
    call_llm(prompt)
  end

  # Section VII: Ambientes y Recursos (LLM generated)
  # Requirements: 11.1, 11.2
  def generate_resources
    prompt = build_resources_prompt
    call_llm(prompt)
  end

  # Section VIII: Evaluación (LLM generated)
  # Requirements: 12.1, 12.2
  def generate_evaluation
    prompt = build_evaluation_prompt
    call_llm(prompt)
  end

  # Section IX: Técnicas e Instrumentos de Evaluación (LLM generated)
  def generate_evaluation_instruments
    prompt = build_evaluation_instruments_prompt
    call_llm(prompt)
  end

  # Section X: Fuentes de Información / Bibliografías (LLM generated)
  def generate_bibliography
    prompt = build_bibliography_prompt
    call_llm(prompt)
  end

  # Broadcasts overall status update via Turbo Streams
  def broadcast_status(message, current_section: nil, total_sections: nil)
    Turbo::StreamsChannel.broadcast_replace_to(
      @syllabus,
      target: "syllabus_status",
      partial: "app/syllabus/status",
      locals: {
        syllabus: @syllabus,
        message: message,
        current_section: current_section,
        total_sections: total_sections
      }
    )
  end

  # Broadcasts section update via Turbo Streams
  def broadcast_section_update(section, status_message = nil)
    partial = if section.general_info?
                "app/syllabus/general_info"
    elsif section.capabilities?
                "app/syllabus/capabilities"
    else
                "app/syllabus/section"
    end

    Turbo::StreamsChannel.broadcast_replace_to(
      @syllabus,
      target: "syllabus_section_#{section.id}",
      partial: partial,
      locals: { section: section, course: @teaching_assignment, status_message: status_message }
    )
  end

  # Broadcasts section error via Turbo Streams
  def broadcast_section_error(section, error_message)
    partial = if section.general_info?
                "app/syllabus/general_info"
    elsif section.capabilities?
                "app/syllabus/capabilities"
    else
                "app/syllabus/section"
    end

    Turbo::StreamsChannel.broadcast_replace_to(
      @syllabus,
      target: "syllabus_section_#{section.id}",
      partial: partial,
      locals: { section: section, course: @teaching_assignment, error_message: error_message }
    )
  end

  # Broadcasts week row addition via Turbo Streams
  def broadcast_week_update(week)
    Turbo::StreamsChannel.broadcast_append_to(
      @syllabus,
      target: "syllabus_weeks",
      partial: "app/syllabus/week_row",
      locals: { week: week }
    )
  end

  # Helper to get section title by type
  def section_title(section_type)
    SECTIONS.find { |s| s[:type] == section_type }&.dig(:title) || section_type.to_s.humanize
  end

  # Calls the LLM API with the given prompt
  # Returns the text content from the LLM response
  def call_llm(prompt)
    chat = RubyLLM.chat(model: RubyLLM.config.default_model)
    response = chat.ask(prompt)
    response.content
  end

  # ============================================
  # PROMPT BUILDERS
  # ============================================

  # Builds prompt for Section II: Sumilla
  # Requirements: 6.1, 6.2, 6.3
  # Based on MINEDU guidelines for Peruvian Technical Higher Education Institutes
  def build_summary_prompt
    indicators_with_contents = format_indicators_with_contents_for_summary

    <<~PROMPT
      Actúa como un especialista en diseño curricular para Institutos de Educación Superior Tecnológicos del Perú.

      Redacta la SUMILLA de la Unidad Didáctica "#{didactic_unit.name}", perteneciente al módulo formativo "#{modular_certification.name}", del programa de estudios "#{academic_program.name}".

      INDICADORES DE LOGRO Y CONTENIDOS (usa EXCLUSIVAMENTE esta información como base):
      #{indicators_with_contents}

      INSTRUCCIONES DE REDACCIÓN:
      - Usa EXCLUSIVAMENTE como base los INDICADORES DE LOGRO y sus CONTENIDOS proporcionados arriba.
      - Integra los contenidos de forma coherente y progresiva.
      - NO agregues temas, herramientas o tecnologías que no estén presentes en los indicadores.
      - Mantén carácter teórico-práctico.
      - Relaciona la unidad con el perfil del egresado del programa "#{academic_program.name}".
      - Usa redacción formal, clara e institucional.
      - Extensión: 1 a 2 párrafos.
      - Redacta en prosa académica, sin listas ni viñetas.
      - Redacta en tercera persona.
      #{academic_approach_context.present? ? "\nEnfoque adicional del docente: #{syllabus.academic_approach}" : ""}

      Genera ÚNICAMENTE el texto de la sumilla, sin títulos ni encabezados.
    PROMPT
  end

  # Builds prompt for Section VI: Metodología
  # Requirements: 10.1, 10.2
  def build_methodology_prompt
    capacity_type = didactic_unit.capacity_type_technical? ? "técnica" : "empleabilidad"

    <<~PROMPT
      Genera la metodología de enseñanza para el siguiente curso:

      Curso: #{didactic_unit.name}
      Tipo de capacidad: #{capacity_type}
      Horas teóricas: #{didactic_unit.theoretical_hours || 0}
      Horas prácticas: #{didactic_unit.practical_hours || 0}
      Modalidad: #{course_offering.modality}
      #{academic_approach_context}

      Requisitos:
      - Incluir metodología para sesiones teóricas
      - Incluir metodología para sesiones prácticas
      - Considerar el tipo de capacidad (#{capacity_type})
      - Proponer estrategias didácticas específicas
      - Incluir técnicas de enseñanza-aprendizaje
      - Mencionar recursos didácticos a utilizar
      - Idioma: Español formal académico
      - Formato: Párrafos descriptivos, puede incluir listas cuando sea apropiado
    PROMPT
  end

  # Builds prompt for Section VII: Ambientes y Recursos
  # Requirements: 11.1, 11.2
  def build_resources_prompt
    capacity_type = didactic_unit.capacity_type_technical? ? "técnica" : "empleabilidad"

    <<~PROMPT
      Genera los ambientes de aprendizaje y recursos para el siguiente curso:

      Curso: #{didactic_unit.name}
      Tipo de capacidad: #{capacity_type}
      Descripción de capacidad: #{didactic_unit.capacity_description}
      Modalidad: #{course_offering.modality}
      Horas teóricas: #{didactic_unit.theoretical_hours || 0}
      Horas prácticas: #{didactic_unit.practical_hours || 0}

      Requisitos:
      - Categorizar en: Espacios físicos, Equipamiento, Software, Materiales bibliográficos
      - Ser específico según el tipo de curso
      - Considerar la modalidad (#{course_offering.modality})
      - Incluir recursos digitales si aplica
      - Idioma: Español formal académico
      - Formato: Listas organizadas por categoría
    PROMPT
  end

  # Builds prompt for Section VIII: Evaluación
  # Requirements: 12.1, 12.2
  def build_evaluation_prompt
    indicators_text = format_indicators_for_prompt

    <<~PROMPT
      Genera la estrategia de evaluación para el siguiente curso:

      Curso: #{didactic_unit.name}
      Duración: 18 semanas (16 regulares + 2 de recuperación)
      Indicadores de capacidad:
      #{indicators_text}

      Requisitos:
      - Incluir criterios de evaluación alineados con los indicadores
      - Proponer pesos/porcentajes para cada tipo de evaluación
      - Considerar evaluación formativa y sumativa
      - Incluir instrumentos de evaluación sugeridos
      - Alinear con la programación de 18 semanas
      - Mencionar evaluación de recuperación (semanas 17-18)
      - Idioma: Español formal académico
      - Formato: Puede incluir tablas o listas estructuradas
    PROMPT
  end

  # Builds prompt for Section IX: Técnicas e Instrumentos de Evaluación
  def build_evaluation_instruments_prompt
    indicators_text = format_indicators_for_prompt
    capacity_type = didactic_unit.capacity_type_technical? ? "técnica" : "empleabilidad"

    <<~PROMPT
      Genera las técnicas e instrumentos de evaluación para el siguiente curso:

      Curso: #{didactic_unit.name}
      Tipo de capacidad: #{capacity_type}
      Descripción de capacidad: #{didactic_unit.capacity_description}
      Indicadores de logro:
      #{indicators_text}

      Requisitos:
      - Listar técnicas de evaluación apropiadas (observación, pruebas, proyectos, etc.)
      - Especificar instrumentos para cada técnica (rúbricas, listas de cotejo, cuestionarios, etc.)
      - Relacionar técnicas/instrumentos con los indicadores de logro
      - Considerar el tipo de capacidad (#{capacity_type})
      - Idioma: Español formal académico
      - Formato: Lista estructurada o tabla
    PROMPT
  end

  # Builds prompt for Section X: Fuentes de Información / Bibliografías
  def build_bibliography_prompt
    <<~PROMPT
      Genera las fuentes de información y bibliografía para el siguiente curso:

      Curso: #{didactic_unit.name}
      Programa: #{academic_program.name}
      Descripción de capacidad: #{didactic_unit.capacity_description}

      Requisitos:
      - Incluir bibliografía básica (libros fundamentales)
      - Incluir bibliografía complementaria
      - Incluir recursos digitales y enlaces web relevantes
      - Usar formato APA para las referencias
      - Priorizar fuentes actualizadas (últimos 5-10 años cuando sea posible)
      - Incluir recursos en español e inglés si aplica
      - Idioma: Español formal académico
      - Formato: Listas organizadas por categoría (Básica, Complementaria, Recursos digitales)
    PROMPT
  end

  # ============================================
  # HELPER METHODS FOR PROMPTS
  # ============================================

  # Formats indicators array for inclusion in prompts
  def format_indicators_for_prompt
    return "No hay indicadores definidos" if didactic_unit.indicators.blank?

    didactic_unit.indicators.map.with_index(1) do |indicator, index|
      description = indicator["description"] || indicator[:description]
      contents = indicator["contents"] || indicator[:contents]
      "#{index}. #{description}#{contents.present? ? " - Contenidos: #{contents}" : ""}"
    end.join("\n")
  end

  # Formats indicators with contents specifically for summary generation
  # Emphasizes the contents as the primary source for the sumilla
  def format_indicators_with_contents_for_summary
    return "No hay indicadores de logro definidos para esta unidad didáctica." if didactic_unit.indicators.blank?

    didactic_unit.indicators.map.with_index(1) do |indicator, index|
      description = indicator["description"] || indicator[:description]
      contents = indicator["contents"] || indicator[:contents]

      parts = [ "Indicador #{index}: #{description}" ]
      parts << "  Contenidos: #{contents}" if contents.present?
      parts.join("\n")
    end.join("\n\n")
  end

  # Returns academic approach context if provided
  def academic_approach_context
    return "" if syllabus.academic_approach.blank?

    "Enfoque del docente: #{syllabus.academic_approach}"
  end
end
