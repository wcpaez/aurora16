# frozen_string_literal: true

# Background job for generating syllabuses with AI
# Handles the asynchronous generation process and error handling
# Requirements: 5.5, 13.1
class SyllabusGenerationJob < ApplicationJob
  queue_as :default

  # Retry configuration for transient failures
  retry_on StandardError, wait: :polynomially_longer, attempts: 3 do |job, error|
    # After all retries exhausted, mark syllabus as failed
    syllabus = Syllabus.find_by(id: job.arguments.first)
    if syllabus
      syllabus.update!(status: :failed)
      broadcast_failure(syllabus, error.message)
    end
    Sentry.capture_exception(error, extra: { syllabus_id: job.arguments.first })
  end

  # Discard job if syllabus no longer exists
  discard_on ActiveRecord::RecordNotFound

  def perform(syllabus_id)
    syllabus = Syllabus.find(syllabus_id)

    # Skip if already completed or currently generating
    return if syllabus.completed?

    SyllabusGeneratorService.new(syllabus).generate
  rescue StandardError => e
    # Update syllabus status to failed
    syllabus&.update!(status: :failed)
    broadcast_failure(syllabus, e.message) if syllabus

    # Report to Sentry
    Sentry.capture_exception(e, extra: { syllabus_id: syllabus_id })

    # Re-raise to trigger retry mechanism
    raise
  end

  private

  # Broadcasts failure status via Turbo Streams
  def broadcast_failure(syllabus, error_message)
    Turbo::StreamsChannel.broadcast_replace_to(
      syllabus,
      target: "syllabus_status",
      partial: "app/syllabus/status",
      locals: { syllabus: syllabus, message: "Error en la generación: #{error_message}" }
    )
  end

  # Class method for retry block
  def self.broadcast_failure(syllabus, error_message)
    Turbo::StreamsChannel.broadcast_replace_to(
      syllabus,
      target: "syllabus_status",
      partial: "app/syllabus/status",
      locals: { syllabus: syllabus, message: "Error en la generación: #{error_message}" }
    )
  end
end
