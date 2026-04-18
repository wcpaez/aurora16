# frozen_string_literal: true

module LearningSessionServices
  # Generates didactic sequence content for a learning session week
  # Follows the same pattern as SyllabusServices::SectionGenerator
  class DidacticSequenceGenerator
    attr_reader :week, :syllabus, :user_context, :previous_content

    def initialize(week, user_context: nil)
      @week = week
      @syllabus = week.syllabus
      @user_context = user_context.presence
      @previous_content = week.didactic_sequence
      @prompts = SyllabusServices::Prompts.new(@syllabus)
      @broadcaster = LearningSessionServices::Broadcaster.new(@week)
    end

    def generate
      @week.update!(didactic_sequence_status: :generating)
      @broadcaster.didactic_sequence_generating

      content = generate_content
      @week.update!(
        didactic_sequence: content,
        didactic_sequence_status: :completed,
        didactic_sequence_generated_at: Time.current,
        didactic_sequence_edited_at: nil
      )

      @broadcaster.didactic_sequence_completed
      { success: true }
    rescue StandardError => e
      @week.update!(didactic_sequence_status: :error)
      @broadcaster.didactic_sequence_error(e.message)
      { success: false, error: e.message }
    end

    private

    def generate_content
      base_prompt = @prompts.didactic_sequence(@week)
      prompt = @prompts.with_context(
        base_prompt,
        user_context: @user_context,
        previous_content: @previous_content
      )
      SyllabusServices::LlmClient.ask(prompt)
    end
  end
end
