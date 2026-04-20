# frozen_string_literal: true

module App
  class LearningSessionsController < BaseController
    before_action :set_course
    before_action :set_week
    before_action :set_learning_session, only: [ :show, :regenerate, :regenerate_section, :update_section, :finalize, :download_document ]
    before_action :ensure_editable, only: [ :regenerate, :regenerate_section, :update_section ]

    def show
      # Render learning session detail view
    end

    def create
      # Check if learning session already exists
      if @week.learning_session_record.present?
        redirect_to app_course_week_learning_session_path(@course, @week),
                    alert: "La sesión de aprendizaje ya existe para esta semana"
        return
      end

      # Create learning session
      @learning_session = @week.build_learning_session_record(
        status: :pending,
        review_status: :draft,
        user_context: learning_session_params[:user_context]
      )

      if @learning_session.save
        # Create the 4 sections
        create_learning_session_sections

        # Enqueue job to generate content
        LearningSessionGenerationJob.perform_later(@learning_session.id)

        redirect_to app_course_week_learning_session_path(@course, @week),
                    notice: "Generando sesión de aprendizaje con IA..."
      else
        redirect_to app_course_syllabus_path(@course),
                    alert: "No se pudo crear la sesión de aprendizaje"
      end
    end

    # POST /app/courses/:course_id/weeks/:week_id/learning_session/regenerate
    # Regenerates the entire learning session by resetting all sections and enqueuing the generation job.
    def regenerate
      @learning_session.transaction do
        @learning_session.update!(status: :generating, completed_at: nil)
        @learning_session.learning_session_sections.update_all(
          status: :pending,
          content: nil,
          generated_at: nil,
          error_message: nil
        )
      end

      LearningSessionGenerationJob.perform_later(@learning_session.id)

      redirect_to app_course_week_learning_session_path(@course, @week)
    end

    # POST /app/courses/:course_id/weeks/:week_id/learning_session/sections/:id/regenerate
    # Regenerates a single section with optional user context (teacher comment).
    def regenerate_section
      @section = @learning_session.learning_session_sections.find(params[:id])
      @section.mark_as_generating!

      LearningSessionSectionRegenerationJob.perform_later(@section.id, params[:user_context])

      respond_to do |format|
        format.html { redirect_to app_course_week_learning_session_path(@course, @week) }
        format.turbo_stream
        format.json { render json: { success: true } }
      end
    end

    # POST /app/courses/:course_id/weeks/:week_id/learning_session/finalize
    # Finalizes the learning session (marks as accepted, no longer editable).
    def finalize
      academic_program = @course.didactic_unit.curriculum_plan.academic_program

      unless academic_program.syllabus_template.attached? || @course.organization.syllabus_template.attached?
        redirect_to app_course_week_learning_session_path(@course, @week),
                    alert: "No se encontró una plantilla de documento. Contacta al administrador."
        return
      end

      if @learning_session.completed? && @learning_session.review_draft?
        @learning_session.finalize!

        GenerateLearningSessionDocumentJob.perform_later(@learning_session.id)

        respond_to do |format|
          format.html { redirect_to app_course_week_learning_session_path(@course, @week), notice: "Sesión de aprendizaje aprobada" }
          format.turbo_stream
        end
      else
        redirect_to app_course_week_learning_session_path(@course, @week),
                    alert: "No se puede aprobar la sesión en su estado actual"
      end
    end

    # GET /app/courses/:course_id/weeks/:week_id/learning_session/download_document
    # Downloads the generated Word document
    def download_document
      unless @learning_session.generated_document.attached?
        redirect_to app_course_week_learning_session_path(@course, @week),
                    alert: "El documento aún no está disponible"
        return
      end

      redirect_to rails_blob_path(@learning_session.generated_document, disposition: "attachment")
    end

    # PATCH /app/courses/:course_id/weeks/:week_id/learning_session/sections/:id
    # Updates a single section's content manually.
    def update_section
      @section = @learning_session.learning_session_sections.find(params[:id])

      if @section.update(content: params[:content], edited_at: Time.current)
        respond_to do |format|
          format.html { redirect_to app_course_week_learning_session_path(@course, @week), notice: "Sección actualizada" }
          format.turbo_stream
          format.json { head :ok }
        end
      else
        respond_to do |format|
          format.html { redirect_to app_course_week_learning_session_path(@course, @week), alert: "No se pudo actualizar" }
          format.json { render json: { error: @section.errors.full_messages }, status: :unprocessable_entity }
        end
      end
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
      @learning_session = @week.learning_session_record

      unless @learning_session
        redirect_to app_course_syllabus_path(@course),
                    alert: "La sesión de aprendizaje no existe para esta semana"
      end
    end

    def ensure_editable
      return if @learning_session&.editable?

      respond_to do |format|
        format.html do
          redirect_to app_course_week_learning_session_path(@course, @week),
                      alert: "La sesión no es editable"
        end
        format.turbo_stream { head :forbidden }
        format.json { head :forbidden }
      end
    end

    def learning_session_params
      params.fetch(:learning_session, {}).permit(:user_context)
    end

    def create_learning_session_sections
      sections = [
        { section_type: :general_info, position: 1 },
        { section_type: :didactic_sequence, position: 2 },
        { section_type: :evaluation_activities, position: 3 },
        { section_type: :checklist, position: 4 }
      ]

      sections.each do |section_attrs|
        @learning_session.learning_session_sections.create!(section_attrs)
      end
    end
  end
end
