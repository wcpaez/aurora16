# frozen_string_literal: true

# Orchestrates AI generation of a learning session by broadcasting progress
# for each of its 4 sections (general_info, didactic_sequence,
# evaluation_activities, checklist).
class LearningSessionGeneratorService
  SECTIONS_ORDER = %i[general_info didactic_sequence evaluation_activities checklist].freeze

  def initialize(learning_session)
    @learning_session = learning_session
    @week = learning_session.syllabus_week
    @syllabus = @week.syllabus
    @prompts = SyllabusServices::Prompts.new(@syllabus)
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

  # Regenerates a single section by type, optionally using user feedback.
  # Mirrors the syllabus per-section regeneration pattern.
  def regenerate_section(section_type, user_context: nil)
    section = @learning_session.learning_session_sections.find_by!(section_type: section_type)
    previous_content = section.content
    section.mark_as_generating!
    @broadcaster.section_update(section)

    content = generate_content(section_type.to_sym, user_context: user_context, previous_content: previous_content)
    section.mark_as_completed!(content)
    @broadcaster.section_update(section)
    { success: true }
  rescue StandardError => e
    section&.mark_as_error!(e.message)
    @broadcaster.section_update(section) if section
    { success: false, error: e.message }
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

  def generate_content(section_type, user_context: nil, previous_content: nil)
    case section_type
    when :general_info
      # Rendered from week data by the partial; no body required.
      ""
    when :didactic_sequence
      generate_didactic_sequence(user_context: user_context, previous_content: previous_content)
    when :evaluation_activities
      generate_evaluation_activities(user_context: user_context, previous_content: previous_content)
    when :checklist
      generate_checklist(user_context: user_context, previous_content: previous_content)
    else
      # TODO: Replace with real AI generation for remaining sections.
      "Contenido generado para #{section_type} (IA pendiente)."
    end
  end

  def generate_didactic_sequence(user_context: nil, previous_content: nil)
    base_prompt = @prompts.didactic_sequence(@week)
    effective_user_context = user_context.presence || @learning_session.user_context.presence
    prompt = @prompts.with_context(
      base_prompt,
      user_context: effective_user_context,
      previous_content: previous_content
    )
    SyllabusServices::LlmClient.ask(prompt)
  end

  def generate_evaluation_activities(user_context: nil, previous_content: nil)
    base_prompt = @prompts.evaluation_activities(@week)
    effective_user_context = user_context.presence || @learning_session.user_context.presence
    prompt = @prompts.with_context(
      base_prompt,
      user_context: effective_user_context,
      previous_content: previous_content
    )
    SyllabusServices::LlmClient.ask(prompt)
  end

  def generate_checklist(user_context: nil, previous_content: nil)
    didactic_sequence_section = @learning_session.learning_session_sections.find_by(section_type: :didactic_sequence)
    evaluation_activities_section = @learning_session.learning_session_sections.find_by(section_type: :evaluation_activities)

    base_prompt = @prompts.checklist(
      @week,
      didactic_sequence_content: didactic_sequence_section&.content,
      evaluation_activities_content: evaluation_activities_section&.content
    )

    effective_user_context = user_context.presence || @learning_session.user_context.presence
    prompt = @prompts.with_context(
      base_prompt,
      user_context: effective_user_context,
      previous_content: previous_content
    )
    SyllabusServices::LlmClient.ask(prompt)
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
