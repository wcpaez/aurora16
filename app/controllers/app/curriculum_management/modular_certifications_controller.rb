# frozen_string_literal: true

module App
  module CurriculumManagement
    class ModularCertificationsController < BaseController
      before_action :set_curriculum_plan
      before_action :set_modular_certification, only: [ :edit, :update, :destroy ]

      # GET /app/curriculum_management/curriculum_plans/:curriculum_plan_id/modular_certifications/new
      def new
        @modular_certification = @curriculum_plan.modular_certifications.build
        # Suggest next position
        @modular_certification.position = (@curriculum_plan.modular_certifications.maximum(:position) || 0) + 1
      end

      # POST /app/curriculum_management/curriculum_plans/:curriculum_plan_id/modular_certifications
      def create
        @modular_certification = @curriculum_plan.modular_certifications.build(modular_certification_params)

        if @modular_certification.save
          flash[:success] = "Módulo formativo creado exitosamente."
          redirect_to app_curriculum_management_curriculum_plan_path(@curriculum_plan)
        else
          flash.now[:error] = "No se pudo crear el módulo formativo."
          render :new, status: :unprocessable_entity
        end
      end

      # GET /app/curriculum_management/curriculum_plans/:curriculum_plan_id/modular_certifications/:id/edit
      def edit
      end

      # PATCH/PUT /app/curriculum_management/curriculum_plans/:curriculum_plan_id/modular_certifications/:id
      def update
        if @modular_certification.update(modular_certification_params)
          flash[:success] = "Módulo formativo actualizado exitosamente."
          redirect_to app_curriculum_management_curriculum_plan_path(@curriculum_plan)
        else
          flash.now[:error] = "No se pudo actualizar el módulo formativo."
          render :edit, status: :unprocessable_entity
        end
      end

      # DELETE /app/curriculum_management/curriculum_plans/:curriculum_plan_id/modular_certifications/:id
      def destroy
        @modular_certification.destroy
        flash[:success] = "Módulo formativo eliminado exitosamente."
        redirect_to app_curriculum_management_curriculum_plan_path(@curriculum_plan)
      rescue ActiveRecord::DeleteRestrictionError
        flash[:error] = "No se puede eliminar el módulo formativo porque tiene unidades didácticas asociadas."
        redirect_to app_curriculum_management_curriculum_plan_path(@curriculum_plan)
      end

      private

      def set_curriculum_plan
        @curriculum_plan = CurriculumPlan.find(params[:curriculum_plan_id])
      end

      def set_modular_certification
        @modular_certification = @curriculum_plan.modular_certifications.find(params[:id])
      end

      def modular_certification_params
        params.require(:modular_certification).permit(
          :name,
          :position,
          :duration_hours,
          :competencies
        )
      end
    end
  end
end
