# frozen_string_literal: true

module App
  module CurriculumManagement
    class AcademicProgramsController < BaseController
      before_action :set_academic_program, only: [ :show, :edit, :update, :destroy ]

      # GET /app/curriculum_management/academic_programs
      def index
        @programs_by_organization = Organization.includes(:academic_programs)
                                                .order(:name)
                                                .map { |org| [ org, org.academic_programs.order(:name) ] }
                                                .to_h
      end

      # GET /app/curriculum_management/academic_programs/:id
      def show
        @curriculum_plans = @academic_program.curriculum_plans.order(active: :desc, created_at: :desc)
      end

      # GET /app/curriculum_management/academic_programs/new
      def new
        @academic_program = AcademicProgram.new(organization_id: params[:organization_id])
        @organizations = Organization.order(:name)
      end

      # POST /app/curriculum_management/academic_programs
      def create
        @academic_program = AcademicProgram.new(academic_program_params)

        if @academic_program.save
          flash[:success] = "Programa académico creado exitosamente."
          redirect_to app_curriculum_management_academic_program_path(@academic_program)
        else
          @organizations = Organization.order(:name)
          flash.now[:error] = "No se pudo crear el programa académico."
          render :new, status: :unprocessable_entity
        end
      end

      # GET /app/curriculum_management/academic_programs/:id/edit
      def edit
        @organizations = Organization.order(:name)
      end

      # PATCH/PUT /app/curriculum_management/academic_programs/:id
      def update
        if @academic_program.update(academic_program_params)
          flash[:success] = "Programa académico actualizado exitosamente."
          redirect_to app_curriculum_management_academic_program_path(@academic_program)
        else
          @organizations = Organization.order(:name)
          flash.now[:error] = "No se pudo actualizar el programa académico."
          render :edit, status: :unprocessable_entity
        end
      end

      # DELETE /app/curriculum_management/academic_programs/:id
      def destroy
        @academic_program.destroy
        flash[:success] = "Programa académico eliminado exitosamente."
        redirect_to app_curriculum_management_academic_programs_path
      rescue ActiveRecord::DeleteRestrictionError
        flash[:error] = "No se puede eliminar el programa académico porque tiene planes de estudio asociados."
        redirect_to app_curriculum_management_academic_program_path(@academic_program)
      end

      private

      def set_academic_program
        @academic_program = AcademicProgram.find(params[:id])
      end

      def academic_program_params
        params.require(:academic_program).permit(:name, :code, :description, :active, :organization_id)
      end
    end
  end
end
