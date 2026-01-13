# frozen_string_literal: true

# Regenerates the 18-week schedule for a syllabus with optional user context
# Based on SyllabusWeeklyScheduleGenerator but supports regeneration with feedback
class SyllabusWeeklyScheduleRegenerator
  attr_reader :syllabus, :didactic_unit, :indicators, :indicator_distribution, :user_context

  def initialize(syllabus, user_context: nil)
    @syllabus = syllabus
    @didactic_unit = syllabus.teaching_assignment.didactic_unit
    @indicators = @didactic_unit.indicators || []
    @indicator_distribution = {}
    @user_context = user_context.presence
  end

  def generate
    distribute_indicators
    generate_regular_weeks
    generate_recovery_weeks
    build_section_metadata
  end

  private

  def distribute_indicators
    return if @indicators.empty?

    total_indicators = @indicators.size

    # Distribuir indicadores uniformemente entre las 16 semanas
    # Cada semana debe tener al menos un indicador asignado
    # Si hay menos indicadores que semanas, se repiten los indicadores
    # Si hay más indicadores que semanas, se agrupan múltiples por semana

    if total_indicators >= 16
      # Más indicadores que semanas: agrupar múltiples indicadores por semana
      indicators_per_week = (total_indicators / 16.0).ceil
      @indicators.each_with_index do |indicator, index|
        week_number = (index / indicators_per_week) + 1
        week_number = [ week_number, 16 ].min
        @indicator_distribution[week_number] ||= []
        @indicator_distribution[week_number] << indicator
      end
    else
      # Menos indicadores que semanas: distribuir uniformemente
      # Calcular cuántas semanas corresponden a cada indicador
      weeks_per_indicator = 16.0 / total_indicators

      @indicators.each_with_index do |indicator, index|
        # Calcular el rango de semanas para este indicador
        start_week = (index * weeks_per_indicator).floor + 1
        end_week = ((index + 1) * weeks_per_indicator).floor
        end_week = [ end_week, 16 ].min

        # Asignar el indicador a todas las semanas de su rango
        (start_week..end_week).each do |week_num|
          @indicator_distribution[week_num] ||= []
          @indicator_distribution[week_num] << indicator
        end
      end

      # Asegurar que todas las semanas tengan al menos un indicador
      (1..16).each do |week_num|
        if @indicator_distribution[week_num].nil? || @indicator_distribution[week_num].empty?
          # Asignar el último indicador a semanas sin asignar
          @indicator_distribution[week_num] = [ @indicators.last ]
        end
      end
    end
  end

  def generate_regular_weeks
    start_date = @syllabus.start_date

    (1..16).each do |week_num|
      week_start = start_date + ((week_num - 1) * 7).days
      week_end = week_start + 6.days
      week_indicators = @indicator_distribution[week_num] || []

      content = generate_week_content(week_num, week_indicators)

      week = @syllabus.syllabus_weeks.create!(
        week_number: week_num,
        week_type: :regular,
        start_date: week_start,
        end_date: week_end,
        capacity_indicator: format_indicators_for_week(week_indicators),
        learning_session: content[:learning_session],
        content_description: content[:content_description],
        session_indicators: content[:session_indicators],
        evaluation_instrument: content[:evaluation_instrument]
      )

      broadcast_week_update(week)
    end
  end

  def generate_recovery_weeks
    start_date = @syllabus.start_date

    week_17_start = start_date + (16 * 7).days
    week_17 = @syllabus.syllabus_weeks.create!(
      week_number: 17,
      week_type: :recovery_process,
      start_date: week_17_start,
      end_date: week_17_start + 6.days,
      capacity_indicator: "Proceso de recuperación",
      learning_session: "Reforzamiento y nivelación",
      content_description: "Revisión de contenidos con dificultades identificadas. " \
                          "Retroalimentación personalizada. Actividades de refuerzo.",
      session_indicators: "Identifica áreas de mejora y aplica estrategias de reforzamiento",
      evaluation_instrument: "Rúbrica de seguimiento"
    )
    broadcast_week_update(week_17)

    week_18_start = start_date + (17 * 7).days
    week_18_end = week_18_start + 6.days
    week_18 = @syllabus.syllabus_weeks.create!(
      week_number: 18,
      week_type: :recovery_evaluation,
      start_date: week_18_start,
      end_date: week_18_end,
      capacity_indicator: "Evaluación de recuperación",
      learning_session: "Evaluación de recuperación",
      content_description: "Evaluación integral de competencias no logradas. " \
                          "Demostración de aprendizajes recuperados.",
      session_indicators: "Demuestra logro de competencias en evaluación de recuperación",
      evaluation_instrument: "Prueba de recuperación"
    )
    broadcast_week_update(week_18)

    @syllabus.update!(end_date: week_18_end)
  end

  def generate_week_content(week_num, week_indicators)
    return default_week_content(week_num) if week_indicators.empty?

    prompt = build_week_prompt(week_num, week_indicators)
    response = call_llm(prompt)
    parse_week_response(response, week_num)
  rescue StandardError => e
    Rails.logger.error("Error generating week #{week_num} content: #{e.message}")
    default_week_content(week_num)
  end

  def build_week_prompt(week_num, week_indicators)
    # Formatear indicadores de logro de la capacidad
    indicators_text = week_indicators.map do |ind|
      description = ind["description"] || ind[:description]
      contents = ind["contents"] || ind[:contents]
      contents.present? ? "#{description}\n   Contenidos sugeridos: #{contents}" : description
    end.join("\n")

    # Obtener información del contexto académico
    curriculum_plan = @didactic_unit.curriculum_plan
    academic_program = curriculum_plan&.academic_program
    modular_certification = @didactic_unit.modular_certification

    base_prompt = <<~PROMPT
      Eres un experto en diseño curricular de educación técnica superior en Perú. Genera el contenido para la Semana #{week_num} de un sílabo académico.

      === CONTEXTO DEL CURSO ===
      Programa de Estudios: #{academic_program&.name || "No especificado"}
      Módulo Formativo: #{modular_certification&.name || "No especificado"}
      Unidad Didáctica: #{@didactic_unit.name}
      Capacidad Terminal: #{@didactic_unit.capacity_description || "No especificada"}
      Horas Teóricas: #{@didactic_unit.theoretical_hours || 0} | Horas Prácticas: #{@didactic_unit.practical_hours || 0}

      === INDICADOR DE LOGRO DE LA CAPACIDAD (para esta semana) ===
      #{indicators_text}

      === QUÉ DEBES GENERAR ===

      1. SESIÓN DE APRENDIZAJE (learning_session):
         - Formato obligatorio: "Actividad #{format("%02d", week_num)}: [Título descriptivo del tema]"
         - El título debe ser específico y técnico, NO genérico
         - Ejemplos buenos: "Actividad 01: Introducción a HTML5 y CSS3", "Actividad 05: Posicionamiento y display en CSS"
         - Ejemplos malos: "Actividad 01: Sesión introductoria", "Actividad 05: Continuación del tema"

      2. CONTENIDO (content_description):
         - Temas específicos separados por guiones (–)
         - Debe ser concreto y técnico, alineado al indicador de logro
         - Ejemplo: "Estructura básica de HTML5 – Visual Studio Code – primeras etiquetas"

      3. INDICADORES DE LOGRO DE LA SESIÓN (session_indicators):
         - Verbo en tercera persona + acción observable + condición
         - Debe ser específico para esta sesión, derivado del indicador de la capacidad
         - Ejemplo: "Reconoce la estructura de un documento HTML y utiliza etiquetas básicas"

      4. INSTRUMENTO DE EVALUACIÓN (evaluation_instrument):
         - "Lista de cotejo" → para verificar criterios específicos en actividades prácticas
         - "Rúbrica" → para proyectos, trabajos integradores o presentaciones
         - "Prueba práctica" → para demostración de habilidades técnicas
         - Las últimas semanas (14-16) suelen usar "Rúbrica" por ser proyectos integradores

      === RESPUESTA (solo JSON, sin explicaciones) ===
      {
        "learning_session": "Actividad #{format("%02d", week_num)}: [título específico]",
        "content_description": "[temas separados por guiones]",
        "session_indicators": "[indicador medible y observable]",
        "evaluation_instrument": "[instrumento apropiado]"
      }
    PROMPT

    # Add user context if provided
    if @user_context.present?
      base_prompt += <<~CONTEXT

        === INSTRUCCIONES ADICIONALES DEL DOCENTE ===
        #{@user_context}

        Considera estas instrucciones para personalizar el contenido.
      CONTEXT
    end

    base_prompt
  end

  def parse_week_response(response, week_num)
    json_match = response.match(/\{[\s\S]*\}/)
    return default_week_content(week_num) unless json_match

    parsed = JSON.parse(json_match[0])
    {
      learning_session: parsed["learning_session"] || "Sesión #{week_num}",
      content_description: parsed["content_description"] || "",
      session_indicators: parsed["session_indicators"] || "",
      evaluation_instrument: parsed["evaluation_instrument"] || "Rúbrica de evaluación"
    }
  rescue JSON::ParserError
    default_week_content(week_num)
  end

  def default_week_content(week_num)
    {
      learning_session: "Sesión de aprendizaje #{week_num}",
      content_description: "Contenido a definir según indicadores del curso",
      session_indicators: "Indicadores a definir",
      evaluation_instrument: "Por definir"
    }
  end

  def format_indicators_for_week(week_indicators)
    return "" if week_indicators.empty?

    week_indicators.map do |ind|
      ind["description"] || ind[:description]
    end.join("; ")
  end

  def build_section_metadata
    {
      total_weeks: 18,
      regular_weeks: 16,
      recovery_weeks: 2,
      start_date: @syllabus.start_date.to_s,
      end_date: (@syllabus.start_date + (17 * 7 + 6).days).to_s,
      indicators_distributed: @indicators.size,
      regenerated_at: Time.current.to_s
    }.to_json
  end

  def call_llm(prompt)
    chat = RubyLLM.chat(model: RubyLLM.config.default_model)
    chat.ask(prompt)
  end

  def broadcast_week_update(week)
    Turbo::StreamsChannel.broadcast_append_to(
      @syllabus,
      target: "syllabus_weeks",
      partial: "app/syllabus/week_card",
      locals: { week: week }
    )
  end
end
