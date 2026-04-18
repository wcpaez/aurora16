# frozen_string_literal: true

# Background job for regenerating a single learning session section
class LearningSessionSectionRegenerationJob < ApplicationJob
  queue_as :default

  retry_on StandardError, wait: :polynomially_longer, attempts: 3 do |job, error|
    section_id = job.arguments.first
    section = LearningSessionSection.find_by(id: section_id)
    if section
      section.update!(status: :error, error_message: error.message)
      Rails.logger.error("LearningSessionSection regeneration failed after retries: #{error.message}")
    end
    Sentry.capture_exception(error, extra: { learning_session_section_id: section_id })
  end

  discard_on ActiveRecord::RecordNotFound

  def perform(section_id, user_context = nil)
    # Ensure Spanish locale for all translations in background job
    I18n.with_locale(:es) do
      section = LearningSessionSection.find(section_id)
      learning_session = section.learning_session

      service = LearningSessionGeneratorService.new(learning_session)
      service.generate_section(section, user_context: user_context)
    end
  rescue StandardError => e
    section = LearningSessionSection.find_by(id: section_id)
    if section
      section.update!(status: :error, error_message: e.message)
      Rails.logger.error("LearningSessionSection regeneration failed: #{e.message}")
    end
    Sentry.capture_exception(e, extra: { learning_session_section_id: section_id })
    raise
  end
end
