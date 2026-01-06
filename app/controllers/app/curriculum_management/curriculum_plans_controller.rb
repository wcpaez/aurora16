# frozen_string_literal: true

module App
  module CurriculumManagement
    class CurriculumPlansController < BaseController
      before_action :set_curriculum_plan, only: [ :show, :edit, :update, :destroy ]

      # GET /app/curriculum_management/curriculum_plans
      def index
        @active_plans = CurriculumPlan.active
                                      .includes(academic_program: :organization)
                                      .order("academic_programs.name", :name)
                                      .references(:academic_programs)
        @historical_plans = CurriculumPlan.historical
                                          .includes(academic_program: :organization)
                                          .order("academic_programs.name", :name)
                                          .references(:academic_programs)
      end

      # GET /app/curriculum_management/curriculum_plans/:id
      def show
        # Load hierarchical data with modules and units
        @modular_certifications = @curriculum_plan.modular_certifications
                                                  .includes(:didactic_units)
                                                  .order(:position)

        # Calculate statistics
        @total_modules = @modular_certifications.count
        @total_units = @curriculum_plan.didactic_units.count
      end

      # GET /app/curriculum_management/curriculum_plans/new
      def new
        @curriculum_plan = CurriculumPlan.new
        @curriculum_plan.academic_program_id = params[:academic_program_id] if params[:academic_program_id]
        @academic_programs = AcademicProgram.active.order(:name)
      end

      # POST /app/curriculum_management/curriculum_plans
      def create
        @curriculum_plan = CurriculumPlan.new(curriculum_plan_params)

        if @curriculum_plan.save
          flash[:success] = "Plan de estudios creado exitosamente."
          redirect_to app_curriculum_management_curriculum_plan_path(@curriculum_plan)
        else
          @academic_programs = AcademicProgram.active.order(:name)
          flash.now[:error] = "No se pudo crear el plan de estudios."
          render :new, status: :unprocessable_entity
        end
      end

      # GET /app/curriculum_management/curriculum_plans/:id/edit
      def edit
        @academic_programs = AcademicProgram.active.order(:name)
      end

      # PATCH/PUT /app/curriculum_management/curriculum_plans/:id
      def update
        if @curriculum_plan.update(curriculum_plan_params)
          flash[:success] = "Plan de estudios actualizado exitosamente."
          redirect_to app_curriculum_management_curriculum_plan_path(@curriculum_plan)
        else
          @academic_programs = AcademicProgram.active.order(:name)
          flash.now[:error] = "No se pudo actualizar el plan de estudios."
          render :edit, status: :unprocessable_entity
        end
      end

      # DELETE /app/curriculum_management/curriculum_plans/:id
      def destroy
        @curriculum_plan.destroy
        flash[:success] = "Plan de estudios eliminado exitosamente."
        redirect_to app_curriculum_management_curriculum_plans_path
      rescue ActiveRecord::DeleteRestrictionError
        flash[:error] = "No se puede eliminar el plan de estudios porque tiene módulos o unidades didácticas asociadas."
        redirect_to app_curriculum_management_curriculum_plan_path(@curriculum_plan)
      end

      private

      def set_curriculum_plan
        @curriculum_plan = CurriculumPlan.includes(academic_program: :organization).find(params[:id])
      end

      def curriculum_plan_params
        params.require(:curriculum_plan).permit(
          :name,
          :duration_years,
          :total_credits,
          :active_from,
          :active_until,
          :active,
          :approved_by,
          :approval_date,
          :academic_program_id
        )
      end
    end
  end
end
