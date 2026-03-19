# frozen_string_literal: true

module Admin
  module CurriculumManagement
    class OrganizationsController < BaseController
      before_action :set_organization, only: [ :show, :edit, :update, :destroy ]

      def index
        @organizations = Organization.all.order(created_at: :desc)
      end

      def show
      end

      def new
        @organization = Organization.new
      end

      def create
        @organization = Organization.new(organization_params)

        if @organization.save
          flash[:success] = "Organización creada exitosamente."
          redirect_to admin_curriculum_management_organization_path(@organization)
        else
          flash.now[:error] = "No se pudo crear la organización."
          render :new, status: :unprocessable_entity
        end
      end

      def edit
      end

      def update
        if @organization.update(organization_params)
          flash[:success] = "Organización actualizada exitosamente."
          redirect_to admin_curriculum_management_organization_path(@organization)
        else
          flash.now[:error] = "No se pudo actualizar la organización."
          render :edit, status: :unprocessable_entity
        end
      end

      def destroy
        @organization.destroy
        flash[:success] = "Organización eliminada exitosamente."
        redirect_to admin_curriculum_management_organizations_path
      rescue ActiveRecord::DeleteRestrictionError
        flash[:error] = "No se puede eliminar la organización porque tiene programas académicos asociados."
        redirect_to admin_curriculum_management_organization_path(@organization)
      end

      private

      def set_organization
        @organization = Organization.includes(academic_programs: :coordinator).find(params[:id])
      end

      def organization_params
        params.require(:organization).permit(:name, :description, :logo, :syllabus_template, :active)
      end
    end
  end
end
