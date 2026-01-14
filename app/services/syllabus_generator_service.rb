# frozen_string_literal: true

# Service for generating AI-powered syllabuses
# Orchestrates the generation of all syllabus sections
class SyllabusGeneratorService
  # Section configuration with order - used by controller for placeholders
  SECTIONS = [
    { type: :general_info, position: 1 },
    { type: :summary, position: 2 },
    { type: :competency_unit, position: 3 },
    { type: :capabilities, position: 4 },
    { type: :weekly_schedule, position: 5 },
    { type: :methodology, position: 6 },
    { type: :resources, position: 7 },
    { type: :evaluation, position: 8 },
    { type: :evaluation_instruments, position: 9 },
    { type: :bibliography, position: 10 }
  ].freeze

  SECTIONS_ORDER = SECTIONS.map { |s| s[:type] }.freeze

  def initialize(syllabus)
    @syllabus = syllabus
    @broadcaster = SyllabusServices::Broadcaster.new(syllabus)
    @start_time = nil
  end

  def generate
    @start_time = Time.current
    @syllabus.update!(status: :generating, llm_model: RubyLLM.config.default_model)
    @broadcaster.status("Iniciando generación del sílabo...", current_section: 0, total_sections: SECTIONS_ORDER.size)

    SECTIONS_ORDER.each_with_index do |section_type, index|
      title = SyllabusServices::SectionGenerator.title_for(section_type)
      @broadcaster.status(title, current_section: index + 1, total_sections: SECTIONS_ORDER.size)
      generate_section(section_type)
    end

    complete_generation
  rescue StandardError => e
    handle_failure(e)
    raise
  end

  private

  def generate_section(section_type)
    section = @syllabus.syllabus_sections.find_by!(section_type: section_type)
    generator = SyllabusServices::SectionGenerator.new(section)
    result = generator.generate
    raise result[:error] if result[:error].present?
  end

  def complete_generation
    duration = (Time.current - @start_time).to_i
    @syllabus.update!(
      status: :completed,
      completed_at: Time.current,
      generation_duration_seconds: duration
    )
    @syllabus.reload
    message = I18n.t("app.syllabus.generation_messages.completed")
    @broadcaster.status(message)
    @broadcaster.toast(message, variant: :purple)
  end

  def handle_failure(error)
    @syllabus.update!(status: :failed)
    @syllabus.reload
    @broadcaster.status("Error en la generación: #{error.message}")
  end
end
