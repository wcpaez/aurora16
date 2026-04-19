# frozen_string_literal: true

# Orchestrates AI generation of a learning session by broadcasting progress
# for each of its 4 sections (general_info, didactic_sequence,
# evaluation_activities, checklist).
class LearningSessionGeneratorService
  SECTIONS_ORDER = %i[general_info didactic_sequence evaluation_activities checklist].freeze

  def initialize(learning_session)
    @learning_session = learning_session
    @broadcaster = LearningSessionServices::Broadcaster.new(learning_session)
    @start_time = nil
  end

  def generate
    @start_time = Time.current
    @learning_session.update!(status: :generating)
    @broadcaster.status(
      "Iniciando generación de la sesión de aprendizaje...",
      current_section: 0,
      total_sections: SECTIONS_ORDER.size
    )

    SECTIONS_ORDER.each_with_index do |section_type, index|
      title = LearningSessionServices::Broadcaster::SECTION_TITLES[section_type.to_s]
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
    section = @learning_session.learning_session_sections.find_by!(section_type: section_type)
    section.mark_as_generating!
    @broadcaster.section_update(section)

    content = generate_content(section_type)
    section.mark_as_completed!(content)
    @broadcaster.section_update(section)
  end

  def generate_content(section_type)
    case section_type
    when :general_info
      # Rendered from week data by the partial; no body required.
      ""
    else
      # TODO: Replace with real AI generation.
      "Contenido generado para #{section_type} (IA pendiente)."
    end
  end

  def complete_generation
    duration = (Time.current - @start_time).to_i
    @learning_session.update!(
      status: :completed,
      completed_at: Time.current,
      generation_duration_seconds: duration
    )
    @learning_session.reload
    @broadcaster.status("¡Sesión de aprendizaje generada exitosamente!")
  end

  def handle_failure(error)
    @learning_session.update!(status: :failed)
    @learning_session.reload
    @broadcaster.status("Error en la generación: #{error.message}")
  end
end
