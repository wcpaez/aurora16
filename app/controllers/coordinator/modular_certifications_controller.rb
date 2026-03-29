# frozen_string_literal: true

module Coordinator
  # Controller for managing modular certifications within coordinator namespace
  # Coordinators can create, edit, and delete modular certifications for their assigned academic program
  class ModularCertificationsController < BaseController
    before_action :set_academic_program
    before_action :validate_coordinator_ownership
    before_action :set_curriculum_plan
    before_action :validate_curriculum_plan_ownership
    before_action :set_modular_certification, only: [ :edit, :update, :destroy ]

    # GET /coordinator/curriculum_plans/:curriculum_plan_id/modular_certifications/new
    def new
      @modular_certification = @curriculum_plan.modular_certifications.build
      @modular_certification.position = (@curriculum_plan.modular_certifications.maximum(:position) || 0) + 1
    end

    # POST /coordinator/curriculum_plans/:curriculum_plan_id/modular_certifications
    def create
      @modular_certification = @curriculum_plan.modular_certifications.build(modular_certification_params)

      if @modular_certification.save
        flash[:success] = "Módulo formativo creado exitosamente."
        redirect_to coordinator_curriculum_plan_path(@curriculum_plan)
      else
        flash.now[:error] = "No se pudo crear el módulo formativo."
        render :new, status: :unprocessable_entity
      end
    end

    # GET /coordinator/curriculum_plans/:curriculum_plan_id/modular_certifications/:id/edit
    def edit
      # @modular_certification is set by before_action
    end

    # PATCH/PUT /coordinator/curriculum_plans/:curriculum_plan_id/modular_certifications/:id
    def update
      if @modular_certification.update(modular_certification_params)
        flash[:success] = "Módulo formativo actualizado exitosamente."
        redirect_to coordinator_curriculum_plan_path(@curriculum_plan)
      else
        flash.now[:error] = "No se pudo actualizar el módulo formativo."
        render :edit, status: :unprocessable_entity
      end
    end

    # DELETE /coordinator/curriculum_plans/:curriculum_plan_id/modular_certifications/:id
    def destroy
      @modular_certification.destroy
      flash[:success] = "Módulo formativo eliminado exitosamente."
      redirect_to coordinator_curriculum_plan_path(@curriculum_plan)
    rescue ActiveRecord::DeleteRestrictionError
      flash[:error] = "No se puede eliminar el módulo formativo porque tiene unidades didácticas asociadas."
      redirect_to coordinator_curriculum_plan_path(@curriculum_plan)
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
                                       .find(params[:curriculum_plan_id])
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

    # Loads the modular certification
    def set_modular_certification
      @modular_certification = @curriculum_plan.modular_certifications.find(params[:id])
    rescue ActiveRecord::RecordNotFound
      flash[:alert] = "Módulo formativo no encontrado."
      redirect_to coordinator_curriculum_plan_path(@curriculum_plan)
    end

    # Strong parameters for modular certification
    def modular_certification_params
      params.require(:modular_certification).permit(:name, :position, :duration_hours, :competencies)
    end
  end
end
