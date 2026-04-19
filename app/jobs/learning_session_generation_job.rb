# frozen_string_literal: true

class LearningSessionGenerationJob < ApplicationJob
  queue_as :default

  discard_on ActiveRecord::RecordNotFound

  def perform(learning_session_id)
    I18n.with_locale(:es) do
      learning_session = LearningSession.find(learning_session_id)
      return if learning_session.completed?

      LearningSessionGeneratorService.new(learning_session).generate
    end
  rescue StandardError => e
    learning_session = LearningSession.find_by(id: learning_session_id)
    learning_session&.update!(status: :failed)
    if learning_session
      LearningSessionServices::Broadcaster.new(learning_session)
                                          .status("Error en la generación: #{e.message}")
    end
    Rails.logger.error("Learning session generation failed: #{e.message}")
    raise
  end
end
