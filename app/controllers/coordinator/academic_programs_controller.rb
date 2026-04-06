# frozen_string_literal: true

module Coordinator
  # Controller for managing academic program editing in coordinator namespace
  # Allows coordinators to edit their assigned academic program
  class AcademicProgramsController < BaseController
    before_action :set_academic_program
    before_action :validate_coordinator_ownership

    # GET /coordinator/academic_program/edit
    # Renders the edit form for the coordinator's academic program
    def edit
      # @academic_program is set by before_action :set_academic_program
      # Simply render the edit view
    end

    # PATCH /coordinator/academic_program
    # Updates the coordinator's academic program with permitted attributes
    def update
      if @academic_program.update(academic_program_params)
        flash[:success] = "Programa académico actualizado exitosamente."
        redirect_to coordinator_root_path
      else
        flash.now[:error] = "No se pudo actualizar el programa académico."
        render :edit, status: :unprocessable_entity
      end
    end

    # DELETE /coordinator/academic_program/remove_template
    # Removes the syllabus template from the academic program
    def remove_template
      if @academic_program.syllabus_template.attached?
        @academic_program.syllabus_template.purge
        flash[:success] = "Plantilla eliminada exitosamente."
      end
      redirect_to edit_coordinator_academic_program_path
    end

    private

    # Sets the academic program from the current user's coordinated program
    # Redirects to coordinator dashboard if no program is assigned
    def set_academic_program
      @academic_program = current_user.coordinated_program

      unless @academic_program
        flash[:alert] = "No tienes un programa académico asignado."
        redirect_to coordinator_root_path
      end
    end

    # Validates that the academic program belongs to the current coordinator
    # Additional validation layer for security
    def validate_coordinator_ownership
      return unless @academic_program

      unless @academic_program.coordinator_id == current_user.id
        flash[:alert] = "No tienes permisos para editar este programa académico."
        redirect_to coordinator_root_path
      end
    end

    # Strong parameters for academic program update
    # Only permits fields that coordinators are allowed to edit
    # Excludes: organization_id, coordinator_id, active
    def academic_program_params
      permitted = params.require(:academic_program).permit(
        :name, :code, :description, :graduation_profile, :syllabus_template,
        specific_competencies: [],
        performance_scopes: [],
        employability_competencies: [ :title, :description ]
      )

      # Clean up empty values from arrays (same logic as admin)
      permitted[:specific_competencies] = permitted[:specific_competencies]&.reject(&:blank?) || []
      permitted[:performance_scopes] = permitted[:performance_scopes]&.reject(&:blank?) || []
      permitted[:employability_competencies] = permitted[:employability_competencies]&.reject { |c| c[:title].blank? && c[:description].blank? } || []

      permitted
    end
  end
end
