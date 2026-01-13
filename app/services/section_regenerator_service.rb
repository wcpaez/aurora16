# frozen_string_literal: true

# Service for regenerating a single syllabus section with user context
# Delegates to Syllabus::SectionGenerator for actual generation
class SectionRegeneratorService
  def initialize(section, user_context: nil)
    @section = section
    @user_context = user_context.presence
    @previous_content = section.content
  end

  def regenerate
    unless regenerable?
      return { success: false, error: "Esta sección no puede ser regenerada" }
    end

    generator = SyllabusServices::SectionGenerator.new(
      @section,
      user_context: @user_context,
      previous_content: @previous_content
    )
    generator.generate
  end

  private

  def regenerable?
    SyllabusServices::SectionGenerator.regenerable?(@section.section_type)
  end
end
