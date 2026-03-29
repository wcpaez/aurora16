# frozen_string_literal: true

module Coordinator
  # Controller for managing curriculum plans within coordinator namespace
  # Coordinators can view, create, and edit curriculum plans for their assigned academic program
  class CurriculumPlansController < BaseController
    before_action :set_academic_program
    before_action :validate_coordinator_ownership
    before_action :set_curriculum_plan, only: [ :show, :edit, :update ]
    before_action :validate_curriculum_plan_ownership, only: [ :show, :edit, :update ]

    # GET /coordinator/curriculum_plans/:id
    def show
      @modular_certifications = @curriculum_plan.modular_certifications
                                                .includes(:didactic_units)
                                                .order(:position)
      @total_modules = @modular_certifications.count
      @total_units = @curriculum_plan.didactic_units.count
    end

    # GET /coordinator/curriculum_plans/new
    def new
      @curriculum_plan = CurriculumPlan.new
      @curriculum_plan.academic_program_id = @academic_program.id
    end

    # POST /coordinator/curriculum_plans
    def create
      @curriculum_plan = CurriculumPlan.new(curriculum_plan_params)
      @curriculum_plan.academic_program_id = @academic_program.id

      if @curriculum_plan.save
        flash[:success] = "Plan de estudios creado exitosamente."
        redirect_to coordinator_curriculum_plan_path(@curriculum_plan)
      else
        flash.now[:error] = "No se pudo guardar el plan de estudios."
        render :new, status: :unprocessable_entity
      end
    end

    # GET /coordinator/curriculum_plans/:id/edit
    def edit
      # @curriculum_plan is set by before_action
    end

    # PATCH/PUT /coordinator/curriculum_plans/:id
    def update
      if @curriculum_plan.update(curriculum_plan_params)
        flash[:success] = "Plan de estudios actualizado exitosamente."
        redirect_to coordinator_curriculum_plan_path(@curriculum_plan)
      else
        flash.now[:error] = "No se pudo actualizar el plan de estudios."
        render :edit, status: :unprocessable_entity
      end
    end

    private

    # Sets the academic program for the current coordinator
    # Loads the program that belongs to the current user as coordinator
    def set_academic_program
      @academic_program = current_user.coordinated_program

      unless @academic_program
        flash[:alert] = "No tienes un programa académico asignado."
        redirect_to coordinator_root_path
      end
    end

    # Validates that the current user is the coordinator of the academic program
    # This is a redundant check since set_academic_program already ensures this,
    # but provides defense in depth
    def validate_coordinator_ownership
      return unless @academic_program

      unless @academic_program.coordinator_id == current_user.id
        flash[:alert] = "No tienes permisos para gestionar este programa."
        redirect_to coordinator_root_path
      end
    end

    # Loads the curriculum plan with necessary associations
    def set_curriculum_plan
      @curriculum_plan = CurriculumPlan.includes(academic_program: :organization)
                                       .find(params[:id])
    rescue ActiveRecord::RecordNotFound
      flash[:alert] = "Plan de estudios no encontrado."
      redirect_to coordinator_root_path
    end

    # Validates that the curriculum plan belongs to the coordinator's academic program
    def validate_curriculum_plan_ownership
      return unless @curriculum_plan && @academic_program

      unless @curriculum_plan.academic_program_id == @academic_program.id
        flash[:alert] = "No tienes permisos para acceder a este plan curricular."
        redirect_to coordinator_root_path
      end
    end

    # Strong parameters for curriculum plan
    def curriculum_plan_params
      params.require(:curriculum_plan).permit(
        :name, :duration_years, :total_credits, :active_from, :active_until,
        :active, :approved_by, :approval_date
      )
    end
  end
end
