# frozen_string_literal: true

module Coordinator
  # Controller for managing didactic units within coordinator namespace
  # Coordinators can create, edit, and delete didactic units for modular certifications
  # in their assigned academic program
  class DidacticUnitsController < BaseController
    before_action :set_academic_program
    before_action :validate_coordinator_ownership
    before_action :set_modular_certification
    before_action :validate_modular_certification_ownership
    before_action :set_didactic_unit, only: [ :edit, :update, :destroy ]

    # GET /coordinator/modular_certifications/:modular_certification_id/didactic_units/new
    def new
      @didactic_unit = @modular_certification.didactic_units.build
      @didactic_unit.curriculum_plan_id = @modular_certification.curriculum_plan_id
    end

    # POST /coordinator/modular_certifications/:modular_certification_id/didactic_units
    def create
      @didactic_unit = @modular_certification.didactic_units.build(didactic_unit_params)
      @didactic_unit.curriculum_plan_id = @modular_certification.curriculum_plan_id

      if @didactic_unit.save
        flash[:success] = "Unidad didáctica creada exitosamente."
        redirect_to coordinator_curriculum_plan_path(@modular_certification.curriculum_plan)
      else
        flash.now[:error] = "No se pudo crear la unidad didáctica."
        render :new, status: :unprocessable_entity
      end
    end

    # GET /coordinator/modular_certifications/:modular_certification_id/didactic_units/:id/edit
    def edit
      # @didactic_unit is set by before_action
    end

    # PATCH/PUT /coordinator/modular_certifications/:modular_certification_id/didactic_units/:id
    def update
      if @didactic_unit.update(didactic_unit_params)
        flash[:success] = "Unidad didáctica actualizada exitosamente."
        redirect_to coordinator_curriculum_plan_path(@modular_certification.curriculum_plan)
      else
        flash.now[:error] = "No se pudo actualizar la unidad didáctica."
        render :edit, status: :unprocessable_entity
      end
    end

    # DELETE /coordinator/modular_certifications/:modular_certification_id/didactic_units/:id
    def destroy
      @didactic_unit.destroy
      flash[:success] = "Unidad didáctica eliminada exitosamente."
      redirect_to coordinator_curriculum_plan_path(@modular_certification.curriculum_plan)
    rescue ActiveRecord::DeleteRestrictionError
      flash[:error] = "No se puede eliminar la unidad didáctica porque tiene ofertas de curso asociadas."
      redirect_to coordinator_curriculum_plan_path(@modular_certification.curriculum_plan)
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

    # Loads the modular certification with necessary associations
    def set_modular_certification
      @modular_certification = ModularCertification.includes(curriculum_plan: { academic_program: :organization })
                                                   .find(params[:modular_certification_id])
    rescue ActiveRecord::RecordNotFound
      flash[:alert] = "Módulo formativo no encontrado."
      redirect_to coordinator_root_path
    end

    # Validates that the modular certification belongs to the coordinator's academic program
    def validate_modular_certification_ownership
      return unless @modular_certification && @academic_program

      unless @modular_certification.curriculum_plan.academic_program_id == @academic_program.id
        flash[:alert] = "No tienes permisos para acceder a este módulo formativo."
        redirect_to coordinator_root_path
      end
    end

    # Loads the didactic unit
    def set_didactic_unit
      @didactic_unit = @modular_certification.didactic_units.find(params[:id])
    rescue ActiveRecord::RecordNotFound
      flash[:alert] = "Unidad didáctica no encontrada."
      redirect_to coordinator_curriculum_plan_path(@modular_certification.curriculum_plan)
    end

    # Strong parameters for didactic unit
    # Includes indicators_attributes for nested JSONB array handling
    def didactic_unit_params
      params.require(:didactic_unit).permit(
        :name,
        :code,
        :capacity_type,
        :capacity_description,
        :theoretical_credits,
        :practical_credits,
        :theoretical_hours,
        :practical_hours,
        :recommended_semester,
        indicators_attributes: [ :description, :contents ]
      )
    end
  end
end
