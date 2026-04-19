# frozen_string_literal: true

# Background job for regenerating a single learning session section
# based on teacher feedback (user_context). Mirrors SectionRegenerationJob
# for syllabus sections.
class LearningSessionSectionRegenerationJob < ApplicationJob
  queue_as :default

  discard_on ActiveRecord::RecordNotFound

  def perform(section_id, user_context = nil)
    I18n.with_locale(:es) do
      section = LearningSessionSection.find(section_id)
      service = LearningSessionGeneratorService.new(section.learning_session)
      service.regenerate_section(section.section_type, user_context: user_context)
    end
  end
end
