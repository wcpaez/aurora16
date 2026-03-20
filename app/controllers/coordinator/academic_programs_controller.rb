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
  end
end
