# frozen_string_literal: true

# Service for generating AI-powered syllabuses
# Orchestrates the generation of all syllabus sections using LLM
class SyllabusGeneratorService
  # Section configuration with order and LLM requirements
  SECTIONS = [
    { type: :general_info, position: 1, requires_llm: false, title: "Información General" },
    { type: :summary, position: 2, requires_llm: true, title: "Sumilla" },
    { type: :competency_unit, position: 3, requires_llm: true, title: "Unidad de Competencia" },
    { type: :capabilities, position: 4, requires_llm: true, title: "Capacidades e Indicadores" },
    { type: :weekly_schedule, position: 5, requires_llm: true, title: "Programación Semanal" },
    { type: :methodology, position: 6, requires_llm: true, title: "Metodología" },
    { type: :resources, position: 7, requires_llm: true, title: "Ambientes y Recursos" },
    { type: :evaluation, position: 8, requires_llm: true, title: "Evaluación" }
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
    broadcast_status("Iniciando generación del sílabo...")

    SECTIONS.each do |section_config|
      generate_section(section_config)
    end

    duration = (Time.current - @start_time).to_i
    @syllabus.update!(
      status: :completed,
      completed_at: Time.current,
      generation_duration_seconds: duration
    )
    broadcast_status("¡Sílabo generado exitosamente!")
  rescue StandardError => e
    @syllabus.update!(status: :failed)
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
      generate_general_info
    else
      ""
    end
  end

  # Generates content using LLM
  def generate_with_llm(section_type)
    case section_type
    when :summary
      generate_summary
    when :competency_unit
      generate_competency_unit
    when :capabilities
      generate_capabilities
    when :weekly_schedule
      generate_weekly_schedule
    when :methodology
      generate_methodology
    when :resources
      generate_resources
    when :evaluation
      generate_evaluation
    else
      ""
    end
  end

  # Section I: Información General (static content from existing data)
  # Generates from: course, didactic_unit, modular_certification, curriculum_plan, academic_program
  # Requirements: 4.1, 4.2, 4.3
  def generate_general_info
    modality_text = case course_offering.modality
    when "in_person" then "Presencial"
    when "virtual" then "Virtual"
    when "hybrid" then "Híbrido"
    else course_offering.modality.humanize
    end

    capacity_type_text = didactic_unit.capacity_type_technical? ? "Técnica" : "Empleabilidad"

    {
      programa_estudios: academic_program.name,
      codigo_programa: academic_program.code,
      plan_curricular: curriculum_plan.name,
      certificacion_modular: modular_certification.name,
      unidad_didactica: didactic_unit.name,
      codigo_unidad: didactic_unit.code,
      creditos: didactic_unit.credits || 0,
      creditos_teoricos: didactic_unit.theoretical_credits || 0,
      creditos_practicos: didactic_unit.practical_credits || 0,
      horas_totales: didactic_unit.total_hours || 0,
      horas_teoricas: didactic_unit.theoretical_hours || 0,
      horas_practicas: didactic_unit.practical_hours || 0,
      semestre_recomendado: didactic_unit.recommended_semester,
      tipo_capacidad: capacity_type_text,
      modalidad: modality_text,
      periodo_academico: academic_period.name,
      codigo_periodo: academic_period.code,
      fecha_inicio_periodo: academic_period.start_date,
      fecha_fin_periodo: academic_period.end_date,
      fecha_inicio_silabo: syllabus.start_date,
      seccion: course_offering.section_code,
      docente: format_teacher_name
    }.to_json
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

  # Section III: Unidad de Competencia (LLM generated)
  # Requirements: 7.1, 7.2
  def generate_competency_unit
    prompt = build_competency_unit_prompt
    call_llm(prompt)
  end

  # Section IV: Capacidades e Indicadores (LLM enhanced)
  # Requirements: 8.1, 8.2, 8.3
  def generate_capabilities
    prompt = build_capabilities_prompt
    call_llm(prompt)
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

  # Broadcasts overall status update via Turbo Streams
  def broadcast_status(message)
    Turbo::StreamsChannel.broadcast_replace_to(
      @syllabus,
      target: "syllabus_status",
      partial: "app/syllabus/status",
      locals: { syllabus: @syllabus, message: message }
    )
  end

  # Broadcasts section update via Turbo Streams
  def broadcast_section_update(section, status_message = nil)
    Turbo::StreamsChannel.broadcast_replace_to(
      @syllabus,
      target: "syllabus_section_#{section.id}",
      partial: "app/syllabus/section",
      locals: { section: section, course: @teaching_assignment, status_message: status_message }
    )
  end

  # Broadcasts section error via Turbo Streams
  def broadcast_section_error(section, error_message)
    Turbo::StreamsChannel.broadcast_replace_to(
      @syllabus,
      target: "syllabus_section_#{section.id}",
      partial: "app/syllabus/section",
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
  def call_llm(prompt)
    chat = RubyLLM.chat(model: RubyLLM.config.default_model)
    chat.ask(prompt)
  end

  # ============================================
  # PROMPT BUILDERS
  # ============================================

  # Builds prompt for Section II: Sumilla
  # Requirements: 6.1, 6.2, 6.3
  def build_summary_prompt
    indicators_text = format_indicators_for_prompt

    <<~PROMPT
      Genera una sumilla académica para el siguiente curso:

      Curso: #{didactic_unit.name}
      Código: #{didactic_unit.code}
      Programa: #{academic_program.name}
      Módulo: #{modular_certification.name}
      Competencias del módulo: #{modular_certification.competencies}
      Descripción de capacidad: #{didactic_unit.capacity_description}
      Indicadores: #{indicators_text}
      #{academic_approach_context}

      Requisitos:
      - Extensión: 150-250 palabras
      - Idioma: Español formal académico
      - Incluir: objetivos del curso, contenidos principales, metodología general
      - No incluir: listas con viñetas, títulos de sección, numeración
      - Redactar en tercera persona
      - Enfocarse en las competencias que el estudiante desarrollará
    PROMPT
  end

  # Builds prompt for Section III: Unidad de Competencia
  # Requirements: 7.1, 7.2
  def build_competency_unit_prompt
    <<~PROMPT
      Genera la unidad de competencia para el siguiente curso:

      Curso: #{didactic_unit.name}
      Módulo: #{modular_certification.name}
      Competencias del módulo: #{modular_certification.competencies}
      Descripción de capacidad: #{didactic_unit.capacity_description}
      Tipo de capacidad: #{didactic_unit.capacity_type_technical? ? "Técnica" : "Empleabilidad"}

      Requisitos:
      - Formato: Una declaración clara de competencia
      - Idioma: Español formal académico
      - Estructura: "Al finalizar la unidad didáctica, el estudiante será capaz de..."
      - Incluir: verbos de acción medibles, contexto de aplicación, criterios de desempeño
      - Extensión: 2-4 oraciones
      - No incluir: listas, viñetas, numeración
    PROMPT
  end

  # Builds prompt for Section IV: Capacidades e Indicadores
  # Requirements: 8.1, 8.2, 8.3
  def build_capabilities_prompt
    indicators_text = format_indicators_for_prompt
    capacity_type = didactic_unit.capacity_type_technical? ? "Capacidades Técnicas" : "Capacidades de Empleabilidad"

    <<~PROMPT
      Mejora y formatea las capacidades e indicadores para el siguiente curso:

      Curso: #{didactic_unit.name}
      Tipo: #{capacity_type}
      Descripción de capacidad: #{didactic_unit.capacity_description}

      Indicadores existentes:
      #{indicators_text}

      Requisitos:
      - Mejorar la redacción y claridad de los indicadores existentes
      - Mantener el contenido técnico original
      - Formato: Lista estructurada con indicadores numerados
      - Cada indicador debe ser medible y observable
      - Usar verbos de acción en infinitivo
      - Idioma: Español formal académico
      - Distinguir claramente entre capacidades técnicas y de empleabilidad si aplica
      - Incluir los contenidos asociados a cada indicador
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

  # Returns academic approach context if provided
  def academic_approach_context
    return "" if syllabus.academic_approach.blank?

    "Enfoque del docente: #{syllabus.academic_approach}"
  end
end
