# frozen_string_literal: true

module Admin
  module CurriculumManagement
    class DidacticUnitsController < BaseController
      before_action :set_modular_certification
      before_action :set_didactic_unit, only: [ :edit, :update, :destroy ]

      def new
        @didactic_unit = @modular_certification.didactic_units.build
        @didactic_unit.curriculum_plan = @modular_certification.curriculum_plan
      end

      def create
        @didactic_unit = @modular_certification.didactic_units.build(didactic_unit_params)
        @didactic_unit.curriculum_plan = @modular_certification.curriculum_plan

        if @didactic_unit.save
          flash[:success] = "Unidad didáctica creada exitosamente."
          redirect_to admin_curriculum_management_curriculum_plan_path(@modular_certification.curriculum_plan)
        else
          flash.now[:error] = "No se pudo crear la unidad didáctica."
          render :new, status: :unprocessable_entity
        end
      end

      def edit
      end

      def update
        if @didactic_unit.update(didactic_unit_params)
          flash[:success] = "Unidad didáctica actualizada exitosamente."
          redirect_to admin_curriculum_management_curriculum_plan_path(@modular_certification.curriculum_plan)
        else
          flash.now[:error] = "No se pudo actualizar la unidad didáctica."
          render :edit, status: :unprocessable_entity
        end
      end

      def destroy
        @didactic_unit.destroy
        flash[:success] = "Unidad didáctica eliminada exitosamente."
        redirect_to admin_curriculum_management_curriculum_plan_path(@modular_certification.curriculum_plan)
      end

      private

      def set_modular_certification
        @modular_certification = ModularCertification.find(params[:modular_certification_id])
      end

      def set_didactic_unit
        @didactic_unit = @modular_certification.didactic_units.find(params[:id])
      end

      def didactic_unit_params
        params.require(:didactic_unit).permit(
          :name, :code, :recommended_semester, :capacity_type, :capacity_description,
          :theoretical_credits, :practical_credits, :theoretical_hours, :practical_hours,
          indicators_attributes: [ :description, :contents ]
        )
      end
    end
  end
end
