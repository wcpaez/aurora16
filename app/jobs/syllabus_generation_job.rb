# frozen_string_literal: true

# Background job for generating syllabuses with AI
# Handles the asynchronous generation process and error handling
class SyllabusGenerationJob < ApplicationJob
  queue_as :default

  retry_on StandardError, wait: :polynomially_longer, attempts: 3 do |job, error|
    syllabus = Syllabus.find_by(id: job.arguments.first)
    if syllabus
      syllabus.update!(status: :failed)
      SyllabusServices::Broadcaster.new(syllabus).status("Error en la generación: #{error.message}")
    end
    Sentry.capture_exception(error, extra: { syllabus_id: job.arguments.first })
  end

  discard_on ActiveRecord::RecordNotFound

  def perform(syllabus_id)
    # Ensure Spanish locale for all translations in background job
    I18n.with_locale(:es) do
      syllabus = Syllabus.find(syllabus_id)
      return if syllabus.completed?

      SyllabusGeneratorService.new(syllabus).generate
    end
  rescue StandardError => e
    syllabus = Syllabus.find_by(id: syllabus_id)
    syllabus&.update!(status: :failed)
    SyllabusServices::Broadcaster.new(syllabus).status("Error en la generación: #{e.message}") if syllabus
    Sentry.capture_exception(e, extra: { syllabus_id: syllabus_id })
    raise
  end
end
