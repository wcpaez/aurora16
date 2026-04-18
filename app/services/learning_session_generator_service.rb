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
    section.update!(
      status: :error,
      error_message: e.message
    )
    broadcast_section_update(section, status: :error, error_message: e.message)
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
      session_name: @week.learning_session,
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
      Genera una sesión de aprendizaje siguiendo exactamente la estructura institucional definida.

      Contexto:
      - Organización: #{context[:organization_name]}
      - Unidad Didáctica: #{context[:didactic_unit_name]} (#{context[:didactic_unit_code]})
      - Semana: #{context[:week_number]}
      - Sesión: #{context[:session_name]}
      - Indicador de logro: #{context[:achievement_indicator]}
      - Horas totales: #{context[:total_hours]} (Teóricas: #{context[:theoretical_hours]}, Prácticas: #{context[:practical_hours]})
      - Instrumento de evaluación: #{context[:evaluation_instrument]}

      Sumilla del sílabo:
      #{context[:syllabus_summary]}

      Competencia del módulo:
      #{context[:syllabus_competency]}

      Metodología del sílabo:
      #{context[:syllabus_methodology]}

      Capacidad de la unidad didáctica:
      #{context[:capacity_description]}
    PROMPT

    section_prompt = section_specific_prompt(section_type, context)

    if user_context.present?
      base_prompt += "\n\nInstrucciones adicionales del usuario:\n#{user_context}"
    end

    base_prompt + "\n\n" + section_prompt
  end

  # Generate section-specific prompts
  def section_specific_prompt(section_type, context)
    case section_type.to_sym
    when :general_info
      <<~PROMPT
        Genera la sección I. Información General con:
        - Sesión de Aprendizaje: #{context[:session_name]}
        - Indicador de logro: #{context[:achievement_indicator]}

        Formato esperado (texto plano):
        Sesión de Aprendizaje: [nombre]
        Indicador de logro: [indicador]
      PROMPT
    when :didactic_sequence_inicio
      <<~PROMPT
        Genera el momento INICIO de la secuencia didáctica con:
        - Estrategia pedagógica apropiada para el inicio de la sesión
        - Actividades enumeradas (3-5 actividades concretas)
        - Recursos necesarios para cada actividad
        - Tiempo en minutos (aproximadamente 20% del tiempo total: #{(context[:total_hours] * 60 * 0.2).round} minutos)

        El momento de INICIO debe:
        - Motivar y captar la atención de los estudiantes
        - Recuperar saberes previos
        - Presentar el propósito de la sesión
        - Generar conflicto cognitivo

        Formato esperado:
        Estrategia: [nombre de la estrategia]

        Actividades:
        1. [Actividad 1]
        2. [Actividad 2]
        3. [Actividad 3]

        Recursos: [lista de recursos]

        Tiempo: [X] minutos
      PROMPT
    when :didactic_sequence_proceso
      <<~PROMPT
        Genera el momento PROCESO de la secuencia didáctica con:
        - Estrategia pedagógica apropiada para el desarrollo de la sesión
        - Actividades enumeradas (5-8 actividades concretas y secuenciales)
        - Recursos necesarios para cada actividad
        - Tiempo en minutos (aproximadamente 60% del tiempo total: #{(context[:total_hours] * 60 * 0.6).round} minutos)

        El momento de PROCESO debe:
        - Desarrollar los contenidos principales
        - Promover la construcción del conocimiento
        - Incluir práctica guiada y autónoma
        - Aplicar el indicador de logro: #{context[:achievement_indicator]}

        Formato esperado:
        Estrategia: [nombre de la estrategia]

        Actividades:
        1. [Actividad 1]
        2. [Actividad 2]
        3. [Actividad 3]
        4. [Actividad 4]
        5. [Actividad 5]

        Recursos: [lista de recursos]

        Tiempo: [X] minutos
      PROMPT
    when :didactic_sequence_cierre
      <<~PROMPT
        Genera el momento CIERRE de la secuencia didáctica con:
        - Estrategia pedagógica apropiada para el cierre de la sesión
        - Actividades enumeradas (2-4 actividades concretas)
        - Recursos necesarios para cada actividad
        - Tiempo en minutos (aproximadamente 20% del tiempo total: #{(context[:total_hours] * 60 * 0.2).round} minutos)

        El momento de CIERRE debe:
        - Consolidar los aprendizajes
        - Realizar metacognición
        - Evaluar el logro del indicador
        - Asignar tareas o extensiones si es necesario

        Formato esperado:
        Estrategia: [nombre de la estrategia]

        Actividades:
        1. [Actividad 1]
        2. [Actividad 2]
        3. [Actividad 3]

        Recursos: [lista de recursos]

        Tiempo: [X] minutos
      PROMPT
    when :evaluation_activity
      <<~PROMPT
        Genera la tabla de actividad de evaluación con:
        - Indicador de logro: #{context[:achievement_indicator]}
        - Técnica de evaluación apropiada
        - Instrumento: #{context[:evaluation_instrument]}
        - Peso (porcentaje) de esta evaluación
        - Momento de aplicación (durante la sesión o al final)

        Formato esperado (tabla HTML):
        <table class="w-full border-collapse border border-neutral-300">
          <tr>
            <th class="border border-neutral-300 px-3 py-2 bg-neutral-100">Indicador de logro</th>
            <th class="border border-neutral-300 px-3 py-2 bg-neutral-100">Técnica</th>
            <th class="border border-neutral-300 px-3 py-2 bg-neutral-100">Instrumento</th>
            <th class="border border-neutral-300 px-3 py-2 bg-neutral-100">Peso</th>
            <th class="border border-neutral-300 px-3 py-2 bg-neutral-100">Momento</th>
          </tr>
          <tr>
            <td class="border border-neutral-300 px-3 py-2">[indicador]</td>
            <td class="border border-neutral-300 px-3 py-2">[técnica]</td>
            <td class="border border-neutral-300 px-3 py-2">[instrumento]</td>
            <td class="border border-neutral-300 px-3 py-2">[peso]%</td>
            <td class="border border-neutral-300 px-3 py-2">[momento]</td>
          </tr>
        </table>
      PROMPT
    when :evaluation_instrument
      if context[:evaluation_instrument]&.downcase&.include?("rúbrica")
        <<~PROMPT
          Genera una rúbrica de evaluación completa con:
          - Criterios de evaluación basados en el indicador: #{context[:achievement_indicator]}
          - Niveles de desempeño (Excelente, Bueno, Regular, Deficiente)
          - Puntajes para cada nivel
          - Descriptores claros para cada criterio y nivel

          Formato esperado (tabla HTML):
          <table class="w-full border-collapse border border-neutral-300">
            <tr>
              <th class="border border-neutral-300 px-3 py-2 bg-neutral-100">Criterio</th>
              <th class="border border-neutral-300 px-3 py-2 bg-neutral-100">Excelente (4)</th>
              <th class="border border-neutral-300 px-3 py-2 bg-neutral-100">Bueno (3)</th>
              <th class="border border-neutral-300 px-3 py-2 bg-neutral-100">Regular (2)</th>
              <th class="border border-neutral-300 px-3 py-2 bg-neutral-100">Deficiente (1)</th>
            </tr>
            [filas con criterios y descriptores]
          </table>
        PROMPT
      else
        <<~PROMPT
          Genera una lista de cotejo completa con:
          - Criterios de evaluación basados en el indicador: #{context[:achievement_indicator]}
          - Indicadores observables y medibles
          - Columnas para Sí/No o Logrado/No Logrado

          Formato esperado (tabla HTML):
          <table class="w-full border-collapse border border-neutral-300">
            <tr>
              <th class="border border-neutral-300 px-3 py-2 bg-neutral-100">N°</th>
              <th class="border border-neutral-300 px-3 py-2 bg-neutral-100">Criterio/Indicador</th>
              <th class="border border-neutral-300 px-3 py-2 bg-neutral-100">Sí</th>
              <th class="border border-neutral-300 px-3 py-2 bg-neutral-100">No</th>
            </tr>
            [filas con criterios]
          </table>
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
