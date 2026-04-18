# frozen_string_literal: true

# Service for generating learning session content with AI
# Follows the same pattern as SyllabusGeneratorService
class LearningSessionGeneratorService
  SECTIONS = [
    { type: :general_info, position: 1 },
    { type: :didactic_sequence_inicio, position: 2 },
    { type: :didactic_sequence_proceso, position: 3 },
    { type: :didactic_sequence_cierre, position: 4 },
    { type: :evaluation_activity, position: 5 },
    { type: :evaluation_instrument, position: 6 }
  ].freeze

  attr_reader :learning_session, :week, :syllabus, :teaching_assignment

  def initialize(learning_session)
    @learning_session = learning_session
    @week = learning_session.syllabus_week
    @syllabus = @week.syllabus
    @teaching_assignment = @syllabus.teaching_assignment
    @didactic_unit = @teaching_assignment.didactic_unit
    @organization = @teaching_assignment.organization
    @course_offering = @teaching_assignment.course_offering
  end

  # Generate all sections sequentially
  def generate_all_sections
    start_time = Time.current

    SECTIONS.each do |config|
      section = @learning_session.learning_session_sections.find_by(section_type: config[:type])
      generate_section(section)
    end

    duration = Time.current - start_time
    @learning_session.update!(
      status: :completed,
      completed_at: Time.current,
      generation_duration_seconds: duration.to_i,
      llm_model: RubyLLM.config.default_model
    )

    # Broadcast completion status
    broadcast_status_update
  rescue StandardError => e
    @learning_session.update!(status: :failed)
    broadcast_status_update
    Rails.logger.error("LearningSession generation failed: #{e.message}")
    raise
  end

  # Generate a single section
  def generate_section(section, user_context: nil)
    return unless section

    section.update!(status: :generating)
    broadcast_section_update(section, status: :generating)

    prompt = build_prompt(section.section_type, user_context)
    response = call_llm(prompt)
    content = parse_response(response, section.section_type)

    section.update!(
      content: content,
      status: :completed,
      generated_at: Time.current,
      edited_at: user_context.present? ? Time.current : nil
    )

    broadcast_section_update(section, status: :completed)
  rescue StandardError => e
    section&.update!(
      status: :error,
      error_message: e.message
    )
    broadcast_section_update(section, status: :error, error_message: e.message) if section
    Rails.logger.error("LearningSessionSection generation failed: #{e.message}")
    raise
  end

  private

  # Build context data from related models
  def build_context_data
    {
      organization_name: @organization.name,
      didactic_unit_name: @didactic_unit.name,
      didactic_unit_code: @didactic_unit.code,
      session_name: @week.session_name,
      achievement_indicator: @week.capacity_indicator,
      session_indicators: @week.session_indicators,
      evaluation_instrument: @week.evaluation_instrument,
      theoretical_hours: @didactic_unit.theoretical_hours || 0,
      practical_hours: @didactic_unit.practical_hours || 0,
      total_hours: (@didactic_unit.theoretical_hours || 0) + (@didactic_unit.practical_hours || 0),
      week_number: @week.week_number,
      syllabus_summary: @syllabus.syllabus_sections.find_by(section_type: :summary)&.content,
      syllabus_competency: @syllabus.syllabus_sections.find_by(section_type: :competency_unit)&.content,
      syllabus_methodology: @syllabus.syllabus_sections.find_by(section_type: :methodology)&.content,
      capacity_description: @didactic_unit.capacity_description
    }
  end

  # Build the complete prompt for a section
  def build_prompt(section_type, user_context = nil)
    context = build_context_data

    base_prompt = <<~PROMPT
      Genera contenido SIMPLE, DIRECTO y CONCISO para una sesión de aprendizaje.

      IMPORTANTE: Sé BREVE. Evita explicaciones largas. Usa formato simple.

      Contexto:
      - Unidad Didáctica: #{context[:didactic_unit_name]}
      - Sesión: #{context[:session_name]}
      - Indicador de logro: #{context[:achievement_indicator]}
      - Horas: #{context[:total_hours]} (Teóricas: #{context[:theoretical_hours]}, Prácticas: #{context[:practical_hours]})
      - Instrumento: #{context[:evaluation_instrument]}
    PROMPT

    section_prompt = section_specific_prompt(section_type, context)

    if user_context.present?
      base_prompt += "\n\nInstrucciones adicionales:\n#{user_context}"
    end

    base_prompt + "\n\n" + section_prompt
  end

  # Generate section-specific prompts
  def section_specific_prompt(section_type, context)
    case section_type.to_sym
    when :general_info
      <<~PROMPT
        Genera la sección I. Información General en formato de tabla markdown SIMPLE.

        Incluye:
        - Nombre de la sesión: #{context[:session_name]}
        - Indicador de logro: #{context[:achievement_indicator]}
        - Duración: #{context[:total_hours]} horas
        - Fecha: [dejar en blanco]

        Formato de tabla markdown simple con 2 columnas.
      PROMPT
    when :didactic_sequence_inicio
      <<~PROMPT
        Genera el momento INICIO en formato de tabla markdown SIMPLE.

        Tiempo: #{(context[:total_hours] * 60 * 0.2).round} minutos

        Formato:
        | Momentos | Estrategias de Enseñanza - Aprendizaje | Recursos / Herramientas | Tiempo |
        |----------|----------------------------------------|------------------------|--------|
        | **INICIO**<br>(Motivación, recuperación de saberes previos y conflicto cognitivo) | **Estrategia:** [nombre breve]<br><br>**Actividades:**<br>- Saludo cordial a los estudiantes.<br>- Toma de asistencia y verificación en el cuaderno de control docente.<br>- Presentación del propósito de la sesión: [propósito breve]<br>- Pregunta detonante: [pregunta]<br>- [1-2 actividades más] | [recursos separados por comas] | #{(context[:total_hours] * 60 * 0.2).round} minutos |
      PROMPT
    when :didactic_sequence_proceso
      <<~PROMPT
        Genera el momento PROCESO en formato de tabla markdown SIMPLE.

        Tiempo: #{(context[:total_hours] * 60 * 0.6).round} minutos
        Debe desarrollar: #{context[:achievement_indicator]}

        Formato:
        | Momentos | Estrategias de Enseñanza - Aprendizaje | Recursos / Herramientas | Tiempo |
        |----------|----------------------------------------|------------------------|--------|
        | **PROCESO**<br>(Construcción del aprendizaje, recepción, elaboración o procesamiento y comunicación del aprendizaje) | **Estrategia:** [nombre breve]<br><br>**Actividades:**<br>- [Actividad 1]<br>- [Actividad 2]<br>- [Actividad 3]<br>- [Actividad 4]<br>- [Actividad 5]<br><br>**Evaluación:**<br>Se aplica una ficha de cotejo durante la observación del trabajo, valorando logros alcanzados. | [recursos separados por comas] | #{(context[:total_hours] * 60 * 0.6).round} minutos |
      PROMPT
    when :didactic_sequence_cierre
      <<~PROMPT
        Genera el momento CIERRE en formato de tabla markdown SIMPLE.

        Tiempo: #{(context[:total_hours] * 60 * 0.2).round} minutos

        Formato:
        | Momentos | Estrategias de Enseñanza - Aprendizaje | Recursos / Herramientas | Tiempo |
        |----------|----------------------------------------|------------------------|--------|
        | **CIERRE**<br>(Transferencia, Meta cognición y Evaluación) | **Estrategia:** [nombre breve]<br><br>**Actividades:**<br>- [Actividad 1: exposición o síntesis]<br>- [Actividad 2: reflexión colectiva con preguntas]<br>- [Actividad 3: refuerzo de idea clave]<br>- Anuncio: En la siguiente sesión [tema siguiente] | [recursos separados por comas] | #{(context[:total_hours] * 60 * 0.2).round} minutos |
      PROMPT
    when :evaluation_activity
      <<~PROMPT
        Genera SOLO la tabla de actividad de evaluación (markdown):

        | Indicador de logro | Técnicas | Instrumentos | Peso o Porcentaje % | Momento |
        |-------------------|----------|--------------|---------------------|---------|
        | #{context[:achievement_indicator]} | Observación directa | #{context[:evaluation_instrument]} | 100 | Proceso |
      PROMPT
    when :evaluation_instrument
      if context[:evaluation_instrument]&.downcase&.include?("rúbrica")
        <<~PROMPT
          Genera una rúbrica SIMPLE (máximo 5 criterios).

          Encabezado:
          **RÚBRICA DE EVALUACIÓN – SESIÓN DE APRENDIZAJE N.º #{context[:week_number]}**

          Unidad Didáctica: #{context[:didactic_unit_name]}
          Indicador de logro: #{context[:achievement_indicator]}
          Escala: Vigesimal (nota de 0 a 20)

          Tabla markdown:
          | N.° | Criterios de Evaluación | Excelente (4 pts) | Bueno (3 pts) | Regular (2 pts) | Deficiente (1 pt) |
          |-----|------------------------|-------------------|---------------|-----------------|-------------------|
          | 1 | [criterio] | [descriptor] | [descriptor] | [descriptor] | [descriptor] |
          | ... | ... | ... | ... | ... | ... |
        PROMPT
      else
        <<~PROMPT
          Genera una lista de cotejo SIMPLE (máximo 6 criterios).

          Encabezado:
          **LISTA DE COTEJO – SESIÓN DE APRENDIZAJE N.º #{context[:week_number]}**

          Unidad Didáctica: #{context[:didactic_unit_name]}
          Indicador de logro: #{context[:achievement_indicator]}
          Escala: Vigesimal (nota de 0 a 20)

          Tabla markdown:
          | N.° | Criterios de Evaluación | Puntaje | Cumple | No Cumple |
          |-----|------------------------|---------|--------|-----------|
          | 1 | [criterio específico] | 3 pts | | |
          | 2 | [criterio específico] | 4 pts | | |
          | 3 | [criterio específico] | 3 pts | | |
          | 4 | [criterio específico] | 3 pts | | |
          | 5 | [criterio específico] | 4 pts | | |
          | 6 | [criterio específico] | 3 pts | | |
          | | **TOTAL** | **20 pts** | | |

          Los puntajes deben sumar 20 puntos.
        PROMPT
      end
    else
      ""
    end
  end

  # Call the LLM service
  def call_llm(prompt)
    chat = RubyLLM.chat(model: RubyLLM.config.default_model)
    response = chat.ask(prompt)
    response.content
  end

  # Parse LLM response based on section type
  def parse_response(response, section_type)
    # For now, return the response as-is
    # Future enhancement: parse and structure the response
    response.strip
  end

  # Broadcast section updates via Turbo Streams
  def broadcast_section_update(section, status:, error_message: nil)
    locals = {
      section: section,
      learning_session: @learning_session,
      course: @teaching_assignment,
      week: @week,
      editable: @learning_session.editable?
    }

    locals[:error_message] = error_message if error_message

    Turbo::StreamsChannel.broadcast_replace_to(
      @learning_session,
      target: "learning_session_section_#{section.id}",
      partial: "app/learning_sessions/section",
      locals: locals
    )
  end

  # Broadcast status banner updates
  def broadcast_status_update
    Turbo::StreamsChannel.broadcast_replace_to(
      @learning_session,
      target: "learning_session_status",
      partial: "app/learning_sessions/status",
      locals: {
        learning_session: @learning_session
      }
    )
  end
end
