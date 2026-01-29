# frozen_string_literal: true

module App
  class SyllabusController < BaseController
    before_action :set_course
    before_action :load_active_courses
    before_action :set_syllabus, only: [ :show, :regenerate, :update_section, :regenerate_section, :update_instructor_info, :finalize, :download_document ]
    before_action :ensure_syllabus_exists, only: [ :show, :regenerate, :update_section, :regenerate_section, :update_instructor_info, :finalize, :download_document ]
    before_action :ensure_syllabus_editable, only: [ :update_section, :regenerate_section, :update_instructor_info, :regenerate ]

    # GET /app/courses/:course_id/syllabus
    # Displays the syllabus for a course
    # Requirements: 1.1, 1.2, 14.1, 14.2
    def show
      @sections = @syllabus.syllabus_sections.order(:position)
      @weeks = @syllabus.syllabus_weeks.order(:week_number)
    end

    # GET /app/courses/:course_id/syllabus/new
    # Redirects to course page where the modal is displayed
    # Requirements: 2.1, 2.2, 2.3
    def new
      redirect_to app_course_path(@course)
    end

    # POST /app/courses/:course_id/syllabus
    # Creates a new syllabus and starts generation
    # Requirements: 2.4, 13.1, 13.2
    def create
      # Prevent duplicate syllabus creation
      if @course.syllabus.present?
        redirect_to app_course_syllabus_path(@course), alert: t("app.syllabus.already_exists")
        return
      end

      @syllabus = @course.build_syllabus(syllabus_params)

      if @syllabus.save
        # Create section placeholders synchronously so they appear immediately
        create_section_placeholders(@syllabus)
        # Enqueue background job for generation
        SyllabusGenerationJob.perform_later(@syllabus.id)
        redirect_to app_course_syllabus_path(@course)
      else
        render :new, status: :unprocessable_entity
      end
    end

    # POST /app/courses/:course_id/syllabus/regenerate
    # Regenerates an existing syllabus
    # Requirements: 1.2, 13.4
    def regenerate
      @syllabus.transaction do
        # Reset syllabus status
        @syllabus.update!(status: :generating, completed_at: nil)
        # Reset all sections to pending
        @syllabus.syllabus_sections.update_all(status: :pending, content: nil, generated_at: nil, error_message: nil)
        # Remove all weeks (will be regenerated)
        @syllabus.syllabus_weeks.destroy_all
      end

      # Enqueue background job for regeneration
      SyllabusGenerationJob.perform_later(@syllabus.id)
      redirect_to app_course_syllabus_path(@course)
    end

    # POST /app/courses/:course_id/syllabus/sections/:id/regenerate
    # Regenerates a single section with optional user context
    def regenerate_section
      @section = @syllabus.syllabus_sections.find(params[:id])

      # Update section status immediately so UI reflects the change
      @section.update!(status: :generating)

      # For weekly_schedule, clear weeks immediately
      if @section.section_type == "weekly_schedule"
        @syllabus.syllabus_weeks.destroy_all
      end

      # Enqueue background job for section regeneration
      SectionRegenerationJob.perform_later(@section.id, params[:user_context])

      respond_to do |format|
        format.html { redirect_to app_course_syllabus_path(@course) }
        format.turbo_stream
        format.json { render json: { success: true, message: t("app.syllabus.section_regeneration_started") } }
      end
    end

    # PATCH /app/courses/:course_id/syllabus/sections/:id
    # Updates a single section's content
    # Requirements: 15.1, 15.2
    def update_section
      @section = @syllabus.syllabus_sections.find(params[:id])

      if @section.update(content: params[:content], edited_at: Time.current)
        respond_to do |format|
          format.html { redirect_to app_course_syllabus_path(@course), notice: t("app.syllabus.section_updated") }
          format.turbo_stream
          format.json { head :ok }
        end
      else
        respond_to do |format|
          format.html { redirect_to app_course_syllabus_path(@course), alert: t("app.syllabus.section_update_failed") }
          format.json { render json: { error: @section.errors.full_messages }, status: :unprocessable_entity }
        end
      end
    end

    # PATCH /app/courses/:course_id/syllabus/update_instructor_info
    # Updates instructor info (shift, formal_name, work_email)
    def update_instructor_info
      if @course.update(instructor_info_params)
        respond_to do |format|
          format.html { redirect_to app_course_syllabus_path(@course), notice: t("app.syllabus.instructor_info_updated") }
          format.json { render json: { success: true } }
        end
      else
        respond_to do |format|
          format.html { redirect_to app_course_syllabus_path(@course), alert: @course.errors.full_messages.join(", ") }
          format.json { render json: { error: @course.errors.full_messages }, status: :unprocessable_entity }
        end
      end
    end

    # POST /app/courses/:course_id/syllabus/finalize
    # Finalizes the syllabus (marks as accepted, no longer editable)
    def finalize
      # Check if organization has a template before allowing finalization
      unless @course.organization.syllabus_template.attached?
        redirect_to app_course_syllabus_path(@course), alert: t("app.syllabus.no_template_error")
        return
      end

      if @syllabus.completed? && @syllabus.review_draft?
        @syllabus.finalize!

        # Enqueue job to generate Word document
        GenerateSyllabusDocumentJob.perform_later(@syllabus.id)

        @sections = @syllabus.syllabus_sections.order(:position)
        @weeks = @syllabus.syllabus_weeks.order(:week_number)
        respond_to do |format|
          format.html { redirect_to app_course_syllabus_path(@course), notice: t("app.syllabus.finalized") }
          format.turbo_stream
        end
      else
        redirect_to app_course_syllabus_path(@course), alert: t("app.syllabus.cannot_finalize")
      end
    end

    # GET /app/courses/:course_id/syllabus/download_document
    # Downloads the generated Word document
    def download_document
      unless @syllabus.generated_document.attached?
        redirect_to app_course_syllabus_path(@course), alert: t("app.syllabus.document_not_ready")
        return
      end

      redirect_to rails_blob_path(@syllabus.generated_document, disposition: "attachment")
    end

    private

    # Sets the course (teaching assignment) from the URL parameter
    # Ensures the current user owns this teaching assignment (Requirement 1.3)
    def set_course
      @course = current_user_courses.find(params[:course_id])
    rescue ActiveRecord::RecordNotFound
      redirect_to app_courses_path, alert: t("app.courses.not_found")
    end

    # Sets the syllabus for the current course
    def set_syllabus
      @syllabus = @course.syllabus
    end

    # Ensures a syllabus exists before accessing show/regenerate/update_section
    def ensure_syllabus_exists
      return if @syllabus.present?

      redirect_to app_course_path(@course)
    end

    # Ensures the syllabus is editable (in draft status)
    def ensure_syllabus_editable
      return if @syllabus&.editable?

      respond_to do |format|
        format.html { redirect_to app_course_syllabus_path(@course), alert: t("app.syllabus.not_editable") }
        format.json { render json: { error: t("app.syllabus.not_editable") }, status: :forbidden }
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

    # Strong parameters for syllabus creation
    def syllabus_params
      params.require(:syllabus).permit(:start_date, :academic_approach)
    end

    # Strong parameters for instructor info
    def instructor_info_params
      params.require(:teaching_assignment).permit(:shift, :formal_name, :work_email)
    end

    # Creates placeholder sections so they appear immediately in the UI
    # The background job will then generate the content for each section
    def create_section_placeholders(syllabus)
      SyllabusGeneratorService::SECTIONS.each do |config|
        syllabus.syllabus_sections.find_or_create_by!(section_type: config[:type]) do |section|
          section.position = config[:position]
          section.status = :pending
        end
      end
    end
  end
end
