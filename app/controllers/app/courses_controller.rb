# frozen_string_literal: true

module App
  class CoursesController < BaseController
    before_action :set_course, only: [ :show, :mark_as_finished, :destroy ]
    before_action :load_active_courses, only: [ :show ]

    # GET /app/courses
    # Displays the user's courses dashboard with active and finished courses
    def index
      courses = CourseService.list_user_courses(current_user)
      @active_courses = courses.active
      @finished_courses = courses.finished
    end

    # GET /app/courses/:id
    # Displays a single course detail page
    def show
      # @course is set by before_action
      # @active_courses is loaded for course switcher
    end

    # GET /app/courses/new
    # Displays the wizard for creating a new course
    def new
      # Check if user can create more courses
      unless current_user.can_create_more_courses?
        flash[:alert] = t("app.courses.create.limit_reached",
                          limit: current_user.active_courses_limit,
                          current: current_user.active_courses_count)
        redirect_to app_courses_path and return
      end

      @wizard_step = determine_wizard_step
      load_wizard_data
    end

    # POST /app/courses
    # Creates a new course using CourseService
    def create
      # Check if user can create more courses
      unless current_user.can_create_more_courses?
        flash[:alert] = t("app.courses.create.limit_reached",
                          limit: current_user.active_courses_limit,
                          current: current_user.active_courses_count)
        redirect_to app_courses_path and return
      end

      result = CourseService.create_course(
        user: current_user,
        organization_id: session[:wizard_organization_id],
        academic_period_id: session[:wizard_period_id],
        didactic_unit_id: params[:didactic_unit_id]
      )

      if result.success?
        clear_wizard_session
        redirect_to app_course_path(result.course), notice: t("app.courses.create.success")
      else
        flash[:alert] = result.error
        redirect_to new_app_course_path(step: 4)
      end
    end

    # POST /app/courses/set_wizard_step
    # Handles wizard step navigation and saves selections
    def set_wizard_step
      case params[:step].to_i
      when 1
        # Save organization selection and move to step 2
        session[:wizard_organization_id] = params[:organization_id]
        session.delete(:wizard_period_id)
        session.delete(:wizard_academic_program_id)
        redirect_to new_app_course_path(step: 2)
      when 2
        # Save academic program selection and move to step 3
        session[:wizard_academic_program_id] = params[:academic_program_id]
        session.delete(:wizard_period_id)
        redirect_to new_app_course_path(step: 3)
      when 3
        # Save period selection and move to step 4
        session[:wizard_period_id] = params[:academic_period_id]
        redirect_to new_app_course_path(step: 4)
      else
        redirect_to new_app_course_path
      end
    end

    # PATCH /app/courses/:id/mark_as_finished
    # Marks a course as finished
    def mark_as_finished
      if @course.active?
        @course.mark_as_finished!
        redirect_to app_courses_path, notice: t("app.courses.mark_as_finished.success")
      else
        redirect_to app_courses_path, alert: t("app.courses.mark_as_finished.already_finished")
      end
    end

    # DELETE /app/courses/:id
    # Deletes a teaching assignment (course)
    def destroy
      if @course.destroy
        redirect_to app_courses_path, notice: t("app.courses.destroy.success")
      else
        redirect_to app_courses_path, alert: t("app.courses.destroy.error")
      end
    end

    private

    def set_course
      @course = current_user_courses.find(params[:id])
      current_user.update_last_active_course!(@course)
    rescue ActiveRecord::RecordNotFound
      redirect_to app_courses_path, alert: t("app.courses.not_found")
    end

    def load_active_courses
      @active_courses = current_user_courses.active
      @current_course = @course
    end

    def current_user_courses
      CourseService.list_user_courses(current_user)
    end

    def determine_wizard_step
      requested_step = params[:step]&.to_i || 1

      # Validate step progression - can't skip ahead
      case requested_step
      when 2
        session[:wizard_organization_id].present? ? 2 : 1
      when 3
        session[:wizard_academic_program_id].present? ? 3 : (session[:wizard_organization_id].present? ? 2 : 1)
      when 4
        if session[:wizard_period_id].present?
          4
        elsif session[:wizard_academic_program_id].present?
          3
        elsif session[:wizard_organization_id].present?
          2
        else
          1
        end
      else
        1
      end
    end

    def load_wizard_data
      case @wizard_step
      when 1
        @organizations = CourseService.available_organizations
      when 2
        @organization = Organization.find_by(id: session[:wizard_organization_id])
        if @organization
          @academic_programs = CourseService.available_academic_programs_for_organization(@organization)
        else
          @wizard_step = 1
          @organizations = CourseService.available_organizations
        end
      when 3
        @academic_program = AcademicProgram.find_by(id: session[:wizard_academic_program_id])
        if @academic_program
          @organization = @academic_program.organization
          @periods = CourseService.active_periods_for(@organization)
        else
          @wizard_step = 2
          @organization = Organization.find_by(id: session[:wizard_organization_id])
          @academic_programs = @organization ? CourseService.available_academic_programs_for_organization(@organization) : []
        end
      when 4
        @academic_program = AcademicProgram.find_by(id: session[:wizard_academic_program_id])
        @period = AcademicPeriod.find_by(id: session[:wizard_period_id])
        if @academic_program && @period
          @organization = @period.organization
          @units_by_plan = CourseService.available_units_for_program_and_period(academic_program: @academic_program, period: @period)
          @taken_unit_ids = CourseService.taken_unit_ids_for(user: current_user, period: @period)
        else
          @wizard_step = 3
          @academic_program = AcademicProgram.find_by(id: session[:wizard_academic_program_id])
          @organization = @academic_program&.organization
          @periods = @organization ? CourseService.active_periods_for(@organization) : []
        end
      end
    end

    def clear_wizard_session
      session.delete(:wizard_organization_id)
      session.delete(:wizard_period_id)
      session.delete(:wizard_academic_program_id)
    end
  end
end
