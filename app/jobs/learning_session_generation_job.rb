# frozen_string_literal: true

# Background job for generating learning sessions with AI
# Handles the asynchronous generation process and error handling
class LearningSessionGenerationJob < ApplicationJob
  queue_as :default

  retry_on StandardError, wait: :polynomially_longer, attempts: 3 do |job, error|
    learning_session = LearningSession.find_by(id: job.arguments.first)
    if learning_session
      learning_session.update!(status: :failed)
      Rails.logger.error("LearningSession generation failed after retries: #{error.message}")
    end
    Sentry.capture_exception(error, extra: { learning_session_id: job.arguments.first })
  end

  discard_on ActiveRecord::RecordNotFound

  def perform(learning_session_id)
    # Ensure Spanish locale for all translations in background job
    I18n.with_locale(:es) do
      learning_session = LearningSession.find(learning_session_id)
      return if learning_session.completed?

      service = LearningSessionGeneratorService.new(learning_session)
      service.generate_all_sections
    end
  rescue StandardError => e
    learning_session = LearningSession.find_by(id: learning_session_id)
    if learning_session
      learning_session.update!(status: :failed)
      Rails.logger.error("LearningSession generation failed: #{e.message}")
    end
    Sentry.capture_exception(e, extra: { learning_session_id: learning_session_id })
    raise
  end
end
