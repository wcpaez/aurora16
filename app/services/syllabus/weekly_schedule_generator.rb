# frozen_string_literal: true

module Syllabus
  # Generates the 18-week schedule for a syllabus
  # Distributes indicators across 16 regular weeks and creates 2 recovery weeks
  # Requirements: 9.1, 9.2, 9.3, 9.4, 9.5
  class WeeklyScheduleGenerator
    attr_reader :syllabus, :didactic_unit, :indicators, :indicator_distribution

    def initialize(syllabus)
      @syllabus = syllabus
      @didactic_unit = syllabus.teaching_assignment.didactic_unit
      @indicators = @didactic_unit.indicators || []
      @indicator_distribution = {}
    end

    def generate
      distribute_indicators
      generate_regular_weeks
      generate_recovery_weeks
      build_section_metadata
    end

    private

    # Distributes indicators proportionally across 16 regular weeks
    # Requirements: 9.4
    def distribute_indicators
      return if @indicators.empty?

      # Calculate how many indicators per week (minimum 1 per week if we have enough)
      total_indicators = @indicators.size
      indicators_per_week = [ (total_indicators / 16.0).ceil, 1 ].max

      @indicators.each_with_index do |indicator, index|
        week_number = (index / indicators_per_week) + 1
        week_number = [ week_number, 16 ].min # Cap at week 16

        @indicator_distribution[week_number] ||= []
        @indicator_distribution[week_number] << indicator
      end
    end

    # Generates the 16 regular weeks with LLM content
    # Requirements: 9.1, 9.3, 9.5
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

    # Generates recovery weeks 17 and 18
    # Requirements: 9.1, 9.2
    def generate_recovery_weeks
      start_date = @syllabus.start_date

      # Week 17: Recovery Process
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

      # Week 18: Recovery Evaluation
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

      # Cache end_date in syllabus
      @syllabus.update!(end_date: week_18_end)
    end

    # Generates content for a single week using LLM
    def generate_week_content(week_num, week_indicators)
      return default_week_content(week_num) if week_indicators.empty?

      prompt = build_week_prompt(week_num, week_indicators)
      response = call_llm(prompt)
      parse_week_response(response, week_num)
    rescue StandardError => e
      Rails.logger.error("Error generating week #{week_num} content: #{e.message}")
      default_week_content(week_num)
    end

    # Builds prompt for generating week content
    def build_week_prompt(week_num, week_indicators)
      indicators_text = week_indicators.map do |ind|
        description = ind["description"] || ind[:description]
        contents = ind["contents"] || ind[:contents]
        "- #{description}#{contents.present? ? " (Contenidos: #{contents})" : ""}"
      end.join("\n")

      <<~PROMPT
        Genera el contenido para la Semana #{week_num} del curso:

        Curso: #{@didactic_unit.name}
        Indicadores de capacidad para esta semana:
        #{indicators_text}

        Horas teóricas: #{@didactic_unit.theoretical_hours || 0}
        Horas prácticas: #{@didactic_unit.practical_hours || 0}
        Tipo de capacidad: #{@didactic_unit.capacity_type_technical? ? "Técnica" : "Empleabilidad"}

        Genera en formato JSON exactamente así:
        {
          "learning_session": "Título breve de la sesión de aprendizaje (máximo 10 palabras)",
          "content_description": "Descripción del contenido a desarrollar (2-3 oraciones)",
          "session_indicators": "Indicadores de logro específicos de la sesión (1-2 oraciones)",
          "evaluation_instrument": "Instrumento de evaluación sugerido (ej: Rúbrica, Lista de cotejo, Prueba práctica)"
        }

        Requisitos:
        - Contenido alineado con los indicadores de la semana
        - Sesión práctica si hay horas prácticas
        - Instrumento de evaluación apropiado al tipo de capacidad
        - Idioma: Español
        - Responder SOLO con el JSON, sin texto adicional
      PROMPT
    end

    # Parses LLM response for week content
    def parse_week_response(response, week_num)
      # Try to extract JSON from the response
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

    # Returns default content when LLM fails or no indicators
    def default_week_content(week_num)
      {
        learning_session: "Sesión de aprendizaje #{week_num}",
        content_description: "Contenido a definir según indicadores del curso",
        session_indicators: "Indicadores a definir",
        evaluation_instrument: "Por definir"
      }
    end

    # Formats indicators for storage in week record
    def format_indicators_for_week(week_indicators)
      return "" if week_indicators.empty?

      week_indicators.map do |ind|
        ind["description"] || ind[:description]
      end.join("; ")
    end

    # Builds metadata for the weekly_schedule section
    def build_section_metadata
      {
        total_weeks: 18,
        regular_weeks: 16,
        recovery_weeks: 2,
        start_date: @syllabus.start_date.to_s,
        end_date: (@syllabus.start_date + (17 * 7 + 6).days).to_s,
        indicators_distributed: @indicators.size
      }.to_json
    end

    # Calls the LLM API
    def call_llm(prompt)
      chat = RubyLLM.chat(model: RubyLLM.config.default_model)
      chat.ask(prompt)
    end

    # Broadcasts week update via Turbo Streams
    def broadcast_week_update(week)
      Turbo::StreamsChannel.broadcast_append_to(
        @syllabus,
        target: "syllabus_weeks",
        partial: "app/syllabus/week_row",
        locals: { week: week }
      )
    end
  end
end
