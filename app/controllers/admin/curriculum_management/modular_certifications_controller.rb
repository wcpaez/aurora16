# frozen_string_literal: true

module Admin
  module CurriculumManagement
    class ModularCertificationsController < BaseController
      before_action :set_curriculum_plan
      before_action :set_modular_certification, only: [ :edit, :update, :destroy, :import_units, :process_import ]

      def new
        @modular_certification = @curriculum_plan.modular_certifications.build
        @modular_certification.position = (@curriculum_plan.modular_certifications.maximum(:position) || 0) + 1
      end

      def create
        @modular_certification = @curriculum_plan.modular_certifications.build(modular_certification_params)

        if @modular_certification.save
          flash[:success] = "Módulo formativo creado exitosamente."
          redirect_to admin_curriculum_management_curriculum_plan_path(@curriculum_plan)
        else
          flash.now[:error] = "No se pudo crear el módulo formativo."
          render :new, status: :unprocessable_entity
        end
      end

      def edit
      end

      def update
        if @modular_certification.update(modular_certification_params)
          flash[:success] = "Módulo formativo actualizado exitosamente."
          redirect_to admin_curriculum_management_curriculum_plan_path(@curriculum_plan)
        else
          flash.now[:error] = "No se pudo actualizar el módulo formativo."
          render :edit, status: :unprocessable_entity
        end
      end

      def destroy
        @modular_certification.destroy
        flash[:success] = "Módulo formativo eliminado exitosamente."
        redirect_to admin_curriculum_management_curriculum_plan_path(@curriculum_plan)
      rescue ActiveRecord::DeleteRestrictionError
        flash[:error] = "No se puede eliminar el módulo formativo porque tiene unidades didácticas asociadas."
        redirect_to admin_curriculum_management_curriculum_plan_path(@curriculum_plan)
      end

      def import_units
        # Vista para subir el archivo Excel
      end

      def process_import
        unless params[:excel_file].present?
          flash[:error] = "Por favor selecciona un archivo Excel."
          render :import_units, status: :unprocessable_entity
          return
        end

        file = params[:excel_file]

        # Validar extensión
        unless file.original_filename.match?(/\.(xlsx|xls)$/i)
          flash[:error] = "El archivo debe ser un Excel (.xlsx o .xls)."
          render :import_units, status: :unprocessable_entity
          return
        end

        # Guardar temporalmente el archivo
        temp_file = Tempfile.new([ "import", File.extname(file.original_filename) ])
        temp_file.binmode
        temp_file.write(file.read)
        temp_file.close

        # Procesar importación
        importer = DidacticUnitImporterService.new(temp_file.path, @modular_certification)

        if importer.import
          flash[:success] = "Importación completada: #{importer.imported_count} unidades importadas."
          flash[:warning] = "#{importer.skipped_count} unidades omitidas (ya existían)." if importer.skipped_count > 0
          redirect_to admin_curriculum_management_curriculum_plan_path(@curriculum_plan)
        else
          flash.now[:error] = "Error en la importación: #{importer.errors.join(', ')}"
          render :import_units, status: :unprocessable_entity
        end
      ensure
        temp_file&.unlink
      end

      private

      def set_curriculum_plan
        @curriculum_plan = CurriculumPlan.find(params[:curriculum_plan_id])
      end

      def set_modular_certification
        @modular_certification = @curriculum_plan.modular_certifications.find(params[:id])
      end

      def modular_certification_params
        params.require(:modular_certification).permit(:name, :position, :duration_hours, :competencies)
      end
    end
  end
end
