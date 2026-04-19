# frozen_string_literal: true

class LearningSessionGenerationJob < ApplicationJob
  queue_as :default

  def perform(learning_session_id)
    learning_session = LearningSession.find(learning_session_id)

    # Mark as generating
    learning_session.update!(status: :generating)
    start_time = Time.current

    begin
      # Generate each section
      learning_session.learning_session_sections.ordered.each do |section|
        generate_section(section)
      end

      # Mark as completed
      duration = (Time.current - start_time).to_i
      learning_session.update!(
        status: :completed,
        completed_at: Time.current,
        generation_duration_seconds: duration
      )

      # Broadcast update via Turbo Stream
      broadcast_completion(learning_session)
    rescue StandardError => e
      learning_session.update!(status: :failed)
      Rails.logger.error("Learning session generation failed: #{e.message}")
      raise
    end
  end

  private

  def generate_section(section)
    section.mark_as_generating!

    # TODO: Implement actual AI generation
    # For now, just mark as completed with placeholder content
    content = "Contenido generado para #{section.section_type}"

    section.mark_as_completed!(content)
  rescue StandardError => e
    section.mark_as_error!(e.message)
    raise
  end

  def broadcast_completion(learning_session)
    # Broadcast to the learning session show page
    # This will update the UI in real-time when generation completes
  end
end
