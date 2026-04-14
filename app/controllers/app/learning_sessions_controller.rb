# frozen_string_literal: true

require "ostruct"

module App
  class LearningSessionsController < BaseController
    before_action :set_course
    before_action :set_week
    before_action :set_learning_session

    def show
      # Render learning session detail view
      # The view will handle different status states through conditionals
    end

    private

    def set_course
      @course = current_user.teaching_assignments.find(params[:course_id])
    rescue ActiveRecord::RecordNotFound
      redirect_to app_root_path, alert: "No tienes permiso para acceder a este curso"
    end

    def set_week
      @week = @course.syllabus.syllabus_weeks.find(params[:week_id])
    rescue ActiveRecord::RecordNotFound
      redirect_to app_course_syllabus_path(@course), alert: "La semana solicitada no existe"
    end

    def set_learning_session
      # Since LearningSession model doesn't exist yet, we'll prepare a stub
      # that returns a status for the view to handle
      @learning_session = OpenStruct.new(
        status: :pending,
        week: @week
      )

      # Set the status for the view (using the helper method from SyllabusWeek)
      @learning_session_status = @week.learning_session_status
    end
  end
end
