# frozen_string_literal: true

module App
  class LearningSessionsController < BaseController
    before_action :set_course
    before_action :set_week
    before_action :set_learning_session, only: [ :show ]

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
