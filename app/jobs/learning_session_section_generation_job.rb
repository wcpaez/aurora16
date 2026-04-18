# frozen_string_literal: true

# Background job for generating learning session sections with AI
# Handles the asynchronous generation process for didactic sequence sections
class LearningSessionSectionGenerationJob < ApplicationJob
  queue_as :default

  retry_on StandardError, wait: :polynomially_longer, attempts: 3 do |job, error|
    week = SyllabusWeek.find_by(id: job.arguments.first)
    if week
      week.update!(didactic_sequence_status: :error)
      LearningSessionServices::Broadcaster.new(week).didactic_sequence_error(error.message)
    end
    Sentry.capture_exception(error, extra: { week_id: job.arguments.first, section_type: job.arguments.second })
  end

  discard_on ActiveRecord::RecordNotFound

  def perform(week_id, section_type, user_context = nil)
    # Ensure Spanish locale for all translations in background job
    I18n.with_locale(:es) do
      week = SyllabusWeek.find(week_id)

      generator = LearningSessionServices::DidacticSequenceGenerator.new(
        week,
        user_context: user_context
      )
      generator.generate
    end
  rescue StandardError => e
    week = SyllabusWeek.find_by(id: week_id)
    if week
      week.update!(didactic_sequence_status: :error)
      LearningSessionServices::Broadcaster.new(week).didactic_sequence_error(e.message)
    end
    Sentry.capture_exception(e, extra: { week_id: week_id, section_type: section_type })
    raise
  end
end
