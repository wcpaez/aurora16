# frozen_string_literal: true

module App
  module CurriculumManagement
    class OrganizationsController < BaseController
      before_action :set_organization, only: [ :show, :edit, :update, :destroy ]

      # GET /app/curriculum_management/organizations
      def index
        @organizations = Organization.all.order(created_at: :desc)
      end

      # GET /app/curriculum_management/organizations/:id
      def show
      end

      # GET /app/curriculum_management/organizations/new
      def new
        @organization = Organization.new
      end

      # POST /app/curriculum_management/organizations
      def create
        @organization = Organization.new(organization_params)

        if @organization.save
          flash[:success] = "Organización creada exitosamente."
          redirect_to app_curriculum_management_organization_path(@organization)
        else
          flash.now[:error] = "No se pudo crear la organización."
          render :new, status: :unprocessable_entity
        end
      end

      # GET /app/curriculum_management/organizations/:id/edit
      def edit
      end

      # PATCH/PUT /app/curriculum_management/organizations/:id
      def update
        if @organization.update(organization_params)
          flash[:success] = "Organización actualizada exitosamente."
          redirect_to app_curriculum_management_organization_path(@organization)
        else
          flash.now[:error] = "No se pudo actualizar la organización."
          render :edit, status: :unprocessable_entity
        end
      end

      # DELETE /app/curriculum_management/organizations/:id
      def destroy
        @organization.destroy
        flash[:success] = "Organización eliminada exitosamente."
        redirect_to app_curriculum_management_organizations_path
      rescue ActiveRecord::DeleteRestrictionError
        flash[:error] = "No se puede eliminar la organización porque tiene programas académicos asociados."
        redirect_to app_curriculum_management_organization_path(@organization)
      end

      private

      def set_organization
        @organization = Organization.find(params[:id])
      end

      def organization_params
        params.require(:organization).permit(:name, :description, :logo)
      end
    end
  end
end
