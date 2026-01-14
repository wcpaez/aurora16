# frozen_string_literal: true

# Background job for regenerating a single syllabus section
class SectionRegenerationJob < ApplicationJob
  queue_as :default

  def perform(section_id, user_context = nil)
    # Ensure Spanish locale for all translations in background job
    I18n.with_locale(:es) do
      section = SyllabusSection.find(section_id)
      service = SectionRegeneratorService.new(section, user_context: user_context)
      service.regenerate
    end
  end
end
