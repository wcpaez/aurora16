# frozen_string_literal: true

module App
  class LearningSessionsController < BaseController
    before_action :set_week
    before_action :set_course
    before_action :load_active_courses
    before_action :set_learning_session, only: [ :show, :regenerate, :regenerate_section ]
    before_action :ensure_learning_session_editable, only: [ :regenerate, :regenerate_section ]

    # GET /app/courses/:course_id/weeks/:week_id/learning_session
    # Displays the learning session for a week
    # Requirements: INT-019-1, INT-019-2
    def show
      # Create learning session if it doesn't exist
      unless @learning_session
        @learning_session = @week.create_learning_session!(status: :generating)
        create_section_placeholders(@learning_session)
        LearningSessionGenerationJob.perform_later(@learning_session.id)
      end

      @sections = @learning_session.learning_session_sections.ordered
    end

    # POST /app/courses/:course_id/weeks/:week_id/learning_session/regenerate
    # Regenerates the entire learning session
    # Requirements: INT-019-2
    def regenerate
      @learning_session.transaction do
        # Reset learning session status
        @learning_session.update!(status: :generating, completed_at: nil)
        # Reset all sections to pending
        @learning_session.learning_session_sections.update_all(
          status: :pending,
          content: nil,
          generated_at: nil,
          edited_at: nil,
          error_message: nil
        )
      end

      # Enqueue background job for regeneration
      LearningSessionGenerationJob.perform_later(@learning_session.id)

      respond_to do |format|
        format.html { redirect_to app_course_week_learning_session_path(@course, @week) }
        format.turbo_stream
        format.json { render json: { success: true, message: t("app.learning_sessions.regeneration_started") } }
      end
    end

    # POST /app/courses/:course_id/weeks/:week_id/learning_session/sections/:id/regenerate
    # Regenerates a single section with optional user context
    # Requirements: INT-019-5
    def regenerate_section
      @section = @learning_session.learning_session_sections.find(params[:id])

      # Update section status immediately so UI reflects the change
      @section.update!(status: :generating)

      # Enqueue background job for section regeneration
      LearningSessionSectionRegenerationJob.perform_later(@section.id, params[:user_context])

      respond_to do |format|
        format.html { redirect_to app_course_week_learning_session_path(@course, @week) }
        format.turbo_stream
        format.json { render json: { success: true, message: t("app.learning_sessions.section_regeneration_started") } }
      end
    end

    private

    # Sets the week (syllabus week) from the URL parameter
    def set_week
      @week = SyllabusWeek.find(params[:week_id])
    rescue ActiveRecord::RecordNotFound
      redirect_to app_courses_path, alert: t("app.learning_sessions.week_not_found")
    end

    # Sets the course (teaching assignment) from the URL parameter
    # Ensures the current user owns this teaching assignment
    def set_course
      @course = current_user_courses.find(params[:course_id])
    rescue ActiveRecord::RecordNotFound
      redirect_to app_courses_path, alert: t("app.courses.not_found")
    end

    # Sets the learning session for the current week
    def set_learning_session
      @learning_session = @week.learning_session
    end

    # Ensures the learning session is editable (syllabus in draft and course active)
    def ensure_learning_session_editable
      return if @learning_session&.editable?

      respond_to do |format|
        format.html do
          redirect_to app_course_week_learning_session_path(@course, @week),
                      alert: t("app.learning_sessions.not_editable")
        end
        format.json { render json: { error: t("app.learning_sessions.not_editable") }, status: :forbidden }
        format.turbo_stream { head :forbidden }
      end
    end

    # Returns the current user's courses (teaching assignments)
    def current_user_courses
      CourseService.list_user_courses(current_user)
    end

    # Loads active courses for the course switcher dropdown
    def load_active_courses
      @active_courses = current_user_courses.active
      @current_course = @course
    end

    # Creates placeholder sections so they appear immediately in the UI
    # The background job will then generate the content for each section
    def create_section_placeholders(learning_session)
      LearningSessionGeneratorService::SECTIONS.each do |config|
        learning_session.learning_session_sections.find_or_create_by!(
          section_type: config[:type]
        ) do |section|
          section.position = config[:position]
          section.status = :pending
        end
      end
    end
  end
end
