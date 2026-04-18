# frozen_string_literal: true

module App
  class LearningSessionsController < BaseController
    before_action :set_course
    before_action :set_week
    before_action :ensure_syllabus_editable, only: [ :generate_didactic_sequence, :regenerate_didactic_sequence ]

    # GET /app/courses/:course_id/weeks/:week_id/learning_session
    # Displays the learning session detail for a specific week
    # Requirements: INT-020-1, INT-020-10
    def show
      @syllabus = @course.syllabus
    end

    # POST /app/courses/:course_id/weeks/:week_id/learning_session/generate_didactic_sequence
    # Generates the didactic sequence section for the learning session
    # Requirements: INT-020-1, INT-020-8
    def generate_didactic_sequence
      @week.update!(didactic_sequence_status: :generating)
      LearningSessionSectionGenerationJob.perform_later(@week.id, :didactic_sequence)

      respond_to do |format|
        format.html { redirect_to app_course_week_learning_session_path(@course, @week) }
        format.turbo_stream
      end
    end

    # GET/POST /app/courses/:course_id/weeks/:week_id/learning_session/regenerate_didactic_sequence
    # GET: Renders the regeneration modal
    # POST: Regenerates the didactic sequence section with optional user context
    # Requirements: INT-020-7, INT-020-8
    def regenerate_didactic_sequence
      if request.post?
        # Process the regeneration for POST requests
        @week.update!(didactic_sequence_status: :generating)
        user_context = params[:user_context]
        LearningSessionSectionGenerationJob.perform_later(@week.id, :didactic_sequence, user_context)

        respond_to do |format|
          format.html { redirect_to app_course_week_learning_session_path(@course, @week) }
          format.turbo_stream
        end
      else
        # Render the modal for GET/HEAD requests (default)
        render partial: "regeneration_modal", locals: { week: @week, course: @course }
      end
    end

    private

    # Sets the course (teaching assignment) from the URL parameter
    # Ensures the current user owns this teaching assignment
    def set_course
      @course = current_user.teaching_assignments.find(params[:course_id])
    rescue ActiveRecord::RecordNotFound
      redirect_to app_courses_path, alert: "Curso no encontrado"
    end

    # Sets the week from the URL parameter
    # Ensures the week belongs to the course's syllabus
    def set_week
      @week = @course.syllabus.syllabus_weeks.find(params[:week_id])
    rescue ActiveRecord::RecordNotFound
      redirect_to app_course_syllabus_path(@course), alert: "Semana no encontrada"
    end

    # Ensures the syllabus is editable (in draft status and course is active)
    # Only applies to generation/regeneration actions
    def ensure_syllabus_editable
      return if @course.syllabus&.editable?

      respond_to do |format|
        format.html do
          redirect_to app_course_week_learning_session_path(@course, @week),
                      alert: "El sílabo no es editable"
        end
        format.turbo_stream { head :forbidden }
      end
    end
  end
end
