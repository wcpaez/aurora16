# frozen_string_literal: true

module SyllabusServices
  # Single source of truth for all syllabus Turbo Stream broadcasts
  # Handles section updates, status messages, and week updates
  class Broadcaster
    attr_reader :syllabus

    def initialize(syllabus)
      @syllabus = syllabus
      @teaching_assignment = syllabus.teaching_assignment
    end

    # ============================================
    # STATUS BROADCASTS
    # ============================================

    def status(message, current_section: nil, total_sections: nil)
      Turbo::StreamsChannel.broadcast_replace_to(
        @syllabus,
        target: "syllabus_status",
        partial: "app/syllabus/status",
        locals: {
          syllabus: @syllabus,
          message: message,
          current_section: current_section,
          total_sections: total_sections
        }
      )

      # Also update header actions when status changes (to show/hide buttons)
      Turbo::StreamsChannel.broadcast_replace_to(
        @syllabus,
        target: "syllabus_header_actions",
        partial: "app/syllabus/header_actions",
        locals: {
          syllabus: @syllabus,
          course: @teaching_assignment
        }
      )

      # Update finalize modal (appears when completed)
      Turbo::StreamsChannel.broadcast_replace_to(
        @syllabus,
        target: "syllabus_finalize_modal",
        partial: "app/syllabus/finalize_modal",
        locals: {
          syllabus: @syllabus,
          course: @teaching_assignment
        }
      )
    end

    # ============================================
    # SECTION BROADCASTS
    # ============================================

    def section_update(section, status_message: nil, error_message: nil)
      partial, locals = partial_for_section(section, status_message, error_message)

      Turbo::StreamsChannel.broadcast_replace_to(
        @syllabus,
        target: "syllabus_section_#{section.id}",
        partial: partial,
        locals: locals
      )

      # Update header actions (to enable/disable buttons based on section status)
      update_header_actions
    end

    def section_generating(section, message = "Generando...")
      section_update(section, status_message: message)
    end

    def section_completed(section)
      section_update(section)
    end

    def section_error(section, error_message)
      section_update(section, error_message: error_message)
    end

    # ============================================
    # HEADER ACTIONS BROADCAST
    # ============================================

    def update_header_actions
      Turbo::StreamsChannel.broadcast_replace_to(
        @syllabus,
        target: "syllabus_header_actions",
        partial: "app/syllabus/header_actions",
        locals: {
          syllabus: @syllabus.reload,
          course: @teaching_assignment
        }
      )
    end

    # ============================================
    # TOAST NOTIFICATIONS
    # ============================================

    def toast(message, variant: :purple)
      Turbo::StreamsChannel.broadcast_replace_to(
        @syllabus,
        target: "syllabus_toast",
        partial: "shared/toast",
        locals: {
          message: message,
          variant: variant
        }
      )
    end

    # ============================================
    # WEEKLY SCHEDULE BROADCASTS
    # ============================================

    def weekly_schedule_generating(section)
      Turbo::StreamsChannel.broadcast_replace_to(
        @syllabus,
        target: "syllabus_section_#{section.id}",
        partial: "app/syllabus/weekly_schedule",
        locals: {
          section: section,
          syllabus: @syllabus,
          weeks: [],
          current_week: nil,
          total_weeks: 18
        }
      )
    end

    def weekly_schedule_progress(current_week, total_weeks)
      section = @syllabus.syllabus_sections.find_by(section_type: :weekly_schedule)
      return unless section

      Turbo::StreamsChannel.broadcast_replace_to(
        @syllabus,
        target: "weekly_schedule_progress",
        partial: "app/syllabus/weekly_schedule_progress",
        locals: {
          current_week: current_week,
          total_weeks: total_weeks
        }
      )
    end

    def weekly_schedule_completed(section)
      Turbo::StreamsChannel.broadcast_replace_to(
        @syllabus,
        target: "syllabus_section_#{section.id}",
        partial: "app/syllabus/weekly_schedule",
        locals: {
          section: section.reload,
          syllabus: @syllabus,
          weeks: @syllabus.syllabus_weeks.order(:week_number)
        }
      )
    end

    private

    def partial_for_section(section, status_message, error_message)
      base_locals = { section: section, course: @teaching_assignment }
      base_locals[:status_message] = status_message if status_message
      base_locals[:error_message] = error_message if error_message

      case section.section_type
      when "general_info"
        [ "app/syllabus/general_info", base_locals ]
      when "capabilities"
        [ "app/syllabus/capabilities", base_locals ]
      when "weekly_schedule"
        weeks = @syllabus.syllabus_weeks.order(:week_number)
        [ "app/syllabus/weekly_schedule", base_locals.merge(weeks: weeks, syllabus: @syllabus) ]
      else
        [ "app/syllabus/section", base_locals ]
      end
    end
  end
end
