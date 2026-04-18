# frozen_string_literal: true

module LearningSessionServices
  class Broadcaster
    def initialize(week)
      @week = week
      @syllabus = week.syllabus
      @teaching_assignment = @syllabus.teaching_assignment
    end

    def didactic_sequence_generating
      broadcast_replace(
        "didactic_sequence_section",
        partial: "app/learning_sessions/didactic_sequence_generating"
      )
    end

    def didactic_sequence_completed
      broadcast_replace(
        "didactic_sequence_section",
        partial: "app/learning_sessions/didactic_sequence_section",
        locals: { week: @week }
      )
    end

    def didactic_sequence_error(error_message)
      broadcast_replace(
        "didactic_sequence_section",
        partial: "app/learning_sessions/didactic_sequence_error",
        locals: { error_message: error_message }
      )
    end

    private

    def broadcast_replace(target, partial:, locals: {})
      Turbo::StreamsChannel.broadcast_replace_to(
        "syllabus_#{@syllabus.id}",
        target: target,
        partial: partial,
        locals: locals
      )
    end
  end
end
