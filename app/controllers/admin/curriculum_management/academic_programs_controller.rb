# frozen_string_literal: true

module Admin
  module CurriculumManagement
    class AcademicProgramsController < BaseController
      before_action :set_academic_program, only: [ :show, :edit, :update, :destroy ]
      before_action :load_coordinators, only: [ :new, :edit, :create, :update ]

      def index
        @programs_by_organization = Organization.includes(academic_programs: :coordinator)
                                                .order(:name)
                                                .map { |org| [ org, org.academic_programs.order(:name) ] }
                                                .to_h
      end

      def show
        @curriculum_plans = @academic_program.curriculum_plans.order(active: :desc, created_at: :desc)
      end

      def new
        @academic_program = AcademicProgram.new(organization_id: params[:organization_id])
        @organizations = Organization.order(:name)
      end

      def create
        @academic_program = AcademicProgram.new(academic_program_params)

        if @academic_program.save
          flash[:success] = "Programa académico creado exitosamente."
          redirect_to admin_curriculum_management_academic_program_path(@academic_program)
        else
          @organizations = Organization.order(:name)
          flash.now[:error] = "No se pudo crear el programa académico."
          render :new, status: :unprocessable_entity
        end
      end

      def edit
        @organizations = Organization.order(:name)
      end

      def update
        if @academic_program.update(academic_program_params)
          flash[:success] = "Programa académico actualizado exitosamente."
          redirect_to admin_curriculum_management_academic_program_path(@academic_program)
        else
          @organizations = Organization.order(:name)
          flash.now[:error] = "No se pudo actualizar el programa académico."
          render :edit, status: :unprocessable_entity
        end
      end

      def destroy
        organization = @academic_program.organization
        @academic_program.destroy
        flash[:success] = "Programa académico eliminado exitosamente."
        redirect_to admin_curriculum_management_organization_path(organization)
      rescue ActiveRecord::DeleteRestrictionError
        flash[:error] = "No se puede eliminar el programa académico porque tiene planes de estudio asociados."
        redirect_to admin_curriculum_management_academic_program_path(@academic_program)
      end

      private

      def set_academic_program
        @academic_program = AcademicProgram.includes(:coordinator).find(params[:id])
      end

      def load_coordinators
        @coordinators = User.coordinators
                           .order(Arel.sql("COALESCE(NULLIF(first_name, ''), email) ASC"))
                           .select(:id, :first_name, :last_name, :email)
      end

      def academic_program_params
        permitted = params.require(:academic_program).permit(
          :name, :code, :description, :active, :organization_id,
          :graduation_profile, :coordinator_id, specific_competencies: [], performance_scopes: [],
          employability_competencies: [ :title, :description ]
        )

        # Clean up empty values from arrays
        permitted[:specific_competencies] = permitted[:specific_competencies]&.reject(&:blank?) || []
        permitted[:performance_scopes] = permitted[:performance_scopes]&.reject(&:blank?) || []
        permitted[:employability_competencies] = permitted[:employability_competencies]&.reject { |c| c[:title].blank? && c[:description].blank? } || []

        permitted
      end
    end
  end
end
