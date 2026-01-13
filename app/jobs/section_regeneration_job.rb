# frozen_string_literal: true

# Background job for regenerating a single syllabus section
class SectionRegenerationJob < ApplicationJob
  queue_as :default

  def perform(section_id, user_context = nil)
    section = SyllabusSection.find(section_id)
    service = SectionRegeneratorService.new(section, user_context: user_context)
    service.regenerate
  end
end
