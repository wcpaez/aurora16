# frozen_string_literal: true

module LearningSessionServices
  # Handles Turbo Stream broadcasts for learning session generation progress
  class Broadcaster
    SECTION_TITLES = {
      "general_info" => "Información General",
      "didactic_sequence" => "Secuencia Didáctica",
      "evaluation_activities" => "Actividades de Evaluación",
      "checklist" => "Lista de Cotejo"
    }.freeze

    TOTAL_SECTIONS = 4

    def initialize(learning_session)
      @learning_session = learning_session
      @week = learning_session.syllabus_week
      @course = learning_session.teaching_assignment
    end

    def update_header_actions
      Turbo::StreamsChannel.broadcast_replace_to(
        @learning_session,
        target: "learning_session_header_actions",
        partial: "app/learning_sessions/header_actions",
        locals: {
          learning_session: @learning_session.reload,
          course: @course,
          week: @week
        }
      )
    end

    def toast(message, variant: :purple)
      Turbo::StreamsChannel.broadcast_replace_to(
        @learning_session,
        target: "learning_session_toast",
        partial: "shared/toast",
        locals: {
          message: message,
          variant: variant,
          toast_id: "learning_session_toast"
        }
      )
    end

    def status(message, current_section: nil, total_sections: nil)
      Turbo::StreamsChannel.broadcast_replace_to(
        @learning_session,
        target: "learning_session_status",
        partial: "app/learning_sessions/status",
        locals: {
          learning_session: @learning_session,
          message: message,
          current_section: current_section,
          total_sections: total_sections
        }
      )
    end

    def section_update(section)
      Turbo::StreamsChannel.broadcast_replace_to(
        @learning_session,
        target: "learning_session_section_#{section.id}",
        partial: "app/learning_sessions/section",
        locals: {
          section: section,
          learning_session: @learning_session,
          week: @week,
          index: section.position - 1
        }
      )
    end
  end
end
