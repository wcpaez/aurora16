# frozen_string_literal: true

module App
  module CurriculumManagement
    class DidacticUnitsController < BaseController
      before_action :set_modular_certification
      before_action :set_didactic_unit, only: [ :edit, :update, :destroy ]

      # GET /app/curriculum_management/modular_certifications/:modular_certification_id/didactic_units/new
      def new
        @didactic_unit = @modular_certification.didactic_units.build
        @didactic_unit.curriculum_plan = @modular_certification.curriculum_plan
      end

      # POST /app/curriculum_management/modular_certifications/:modular_certification_id/didactic_units
      def create
        @didactic_unit = @modular_certification.didactic_units.build(didactic_unit_params)
        @didactic_unit.curriculum_plan = @modular_certification.curriculum_plan

        if @didactic_unit.save
          flash[:success] = "Unidad didáctica creada exitosamente."
          redirect_to app_curriculum_management_curriculum_plan_path(@modular_certification.curriculum_plan)
        else
          flash.now[:error] = "No se pudo crear la unidad didáctica."
          render :new, status: :unprocessable_entity
        end
      end

      # GET /app/curriculum_management/modular_certifications/:modular_certification_id/didactic_units/:id/edit
      def edit
      end

      # PATCH/PUT /app/curriculum_management/modular_certifications/:modular_certification_id/didactic_units/:id
      def update
        if @didactic_unit.update(didactic_unit_params)
          flash[:success] = "Unidad didáctica actualizada exitosamente."
          redirect_to app_curriculum_management_curriculum_plan_path(@modular_certification.curriculum_plan)
        else
          flash.now[:error] = "No se pudo actualizar la unidad didáctica."
          render :edit, status: :unprocessable_entity
        end
      end

      # DELETE /app/curriculum_management/modular_certifications/:modular_certification_id/didactic_units/:id
      def destroy
        @didactic_unit.destroy
        flash[:success] = "Unidad didáctica eliminada exitosamente."
        redirect_to app_curriculum_management_curriculum_plan_path(@modular_certification.curriculum_plan)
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
          :name,
          :code,
          :credits,
          :total_hours,
          :recommended_semester,
          :learning_outcomes
        )
      end
    end
  end
end
