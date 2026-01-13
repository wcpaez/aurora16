# frozen_string_literal: true

module SyllabusServices
  # Generates weekly schedule for a syllabus
  # Handles both initial generation and regeneration with user context
  class WeeklyScheduleGenerator
    attr_reader :syllabus, :user_context

    def initialize(syllabus, user_context: nil)
      @syllabus = syllabus
      @didactic_unit = syllabus.teaching_assignment.didactic_unit
      @indicators = @didactic_unit.indicators || []
      @indicator_distribution = {}
      @user_context = user_context.presence
      @prompts = Prompts.new(syllabus)
      @broadcaster = Broadcaster.new(syllabus)
    end

    def generate
      distribute_indicators
      generate_regular_weeks
      generate_recovery_weeks
      build_metadata
    end

    private

    def distribute_indicators
      return if @indicators.empty?

      total = @indicators.size
      if total >= 16
        distribute_many_indicators(total)
      else
        distribute_few_indicators(total)
      end
    end

    def distribute_many_indicators(total)
      per_week = (total / 16.0).ceil
      @indicators.each_with_index do |ind, i|
        week = [ i / per_week + 1, 16 ].min
        (@indicator_distribution[week] ||= []) << ind
      end
    end

    def distribute_few_indicators(total)
      weeks_per = 16.0 / total
      @indicators.each_with_index do |ind, i|
        start_week = (i * weeks_per).floor + 1
        end_week = [ ((i + 1) * weeks_per).floor, 16 ].min
        (start_week..end_week).each { |w| (@indicator_distribution[w] ||= []) << ind }
      end
      # Ensure all weeks have at least one indicator
      (1..16).each { |w| @indicator_distribution[w] ||= [ @indicators.last ] }
    end

    def generate_regular_weeks
      @generated_weeks = [] # Track generated weeks for context

      (1..16).each do |week_number|
        # Broadcast progress
        @broadcaster.weekly_schedule_progress(week_number, 18)

        week_start = @syllabus.start_date + ((week_number - 1) * 7).days
        week_end = week_start + 6.days
        indicators_for_week = @indicator_distribution[week_number] || []

        # Find previous weeks with same indicators for context
        previous_weeks_context = find_previous_weeks_with_same_indicators(week_number, indicators_for_week)

        content = generate_week_content(week_number, indicators_for_week, previous_weeks_context)

        @syllabus.syllabus_weeks.create!(
          week_number: week_number,
          week_type: :regular,
          start_date: week_start,
          end_date: week_end,
          capacity_indicator: format_indicators(indicators_for_week),
          learning_session: content[:learning_session],
          content_description: content[:content_description],
          session_indicators: content[:session_indicators],
          evaluation_instrument: content[:evaluation_instrument]
        )

        # Store for future context
        @generated_weeks << {
          week_number: week_number,
          indicators: indicators_for_week,
          content: content
        }
      end
    end

    def find_previous_weeks_with_same_indicators(current_week, current_indicators)
      return [] if @generated_weeks.blank? || current_indicators.blank?

      current_indicator_ids = current_indicators.map { |i| i["description"] || i[:description] }

      @generated_weeks.select do |week_data|
        week_indicator_ids = week_data[:indicators].map { |i| i["description"] || i[:description] }
        (current_indicator_ids & week_indicator_ids).any?
      end
    end

    def generate_recovery_weeks
      # Week 17: Recovery process
      week_17_start = @syllabus.start_date + (16 * 7).days
      @syllabus.syllabus_weeks.create!(
        week_number: 17,
        week_type: :recovery_process,
        start_date: week_17_start,
        end_date: week_17_start + 6.days,
        capacity_indicator: "Proceso de recuperación",
        learning_session: "Proceso de Recuperación",
        content_description: "Revisión de contenidos. Retroalimentación personalizada.",
        session_indicators: "Identifica áreas de mejora",
        evaluation_instrument: "Rúbrica de seguimiento"
      )

      # Week 18: Recovery evaluation
      week_18_start = @syllabus.start_date + (17 * 7).days
      @syllabus.syllabus_weeks.create!(
        week_number: 18,
        week_type: :recovery_evaluation,
        start_date: week_18_start,
        end_date: week_18_start + 6.days,
        capacity_indicator: "Evaluación de recuperación",
        learning_session: "Evaluación de Recuperación",
        content_description: "Evaluación integral de competencias no logradas.",
        session_indicators: "Demuestra logro de competencias",
        evaluation_instrument: "Prueba de recuperación"
      )

      @syllabus.update!(end_date: week_18_start + 6.days)
    end

    def generate_week_content(week_number, indicators_for_week, previous_weeks_context = [])
      prompt = @prompts.weekly_schedule(week_number, indicators_for_week, previous_weeks_context)
      prompt = @prompts.with_context(prompt, user_context: @user_context) if @user_context.present?

      response = LlmClient.ask(prompt)
      parse_week_response(response, week_number)
    rescue StandardError => e
      Rails.logger.error("Week #{week_number} generation error: #{e.message}")
      default_week_content(week_number)
    end

    def parse_week_response(response, week_number)
      match = response.to_s.match(/\{[^}]+\}/)
      return default_week_content(week_number) unless match

      parsed = JSON.parse(match[0])
      {
        learning_session: parsed["learning_session"],
        content_description: parsed["content_description"],
        session_indicators: parsed["session_indicators"],
        evaluation_instrument: parsed["evaluation_instrument"]
      }
    rescue JSON::ParserError
      default_week_content(week_number)
    end

    def default_week_content(week_number)
      {
        learning_session: "Sesión #{week_number}",
        content_description: "Por definir",
        session_indicators: "Por definir",
        evaluation_instrument: "Por definir"
      }
    end

    def format_indicators(indicators)
      indicators.map { |i| i["description"] || i[:description] }.join("; ")
    end

    def build_metadata
      {
        total_weeks: 18,
        regular_weeks: 16,
        recovery_weeks: 2,
        start_date: @syllabus.start_date.to_s,
        end_date: (@syllabus.start_date + 125.days).to_s,
        indicators_distributed: @indicators.size,
        generated_at: Time.current.to_s
      }.to_json
    end
  end
end
