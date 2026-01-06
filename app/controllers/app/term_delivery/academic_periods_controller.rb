# frozen_string_literal: true

module App
  module TermDelivery
    class AcademicPeriodsController < BaseController
      before_action :set_organization
      before_action :set_academic_period, only: [ :show, :edit, :update, :destroy ]

      # GET /app/term_delivery/organizations/:organization_id/academic_periods
      def index
        @academic_periods = @organization.academic_periods.recent_first
      end

      # GET /app/term_delivery/organizations/:organization_id/academic_periods/:id
      def show
        @course_offerings = @academic_period.course_offerings
          .includes(:didactic_unit, :teaching_assignment)
        @statistics = calculate_statistics
      end

      # GET /app/term_delivery/organizations/:organization_id/academic_periods/new
      def new
        @academic_period = @organization.academic_periods.build
      end

      # POST /app/term_delivery/organizations/:organization_id/academic_periods
      def create
        @academic_period = @organization.academic_periods.build(academic_period_params)

        if @academic_period.save
          flash[:success] = t("term_delivery.academic_periods.messages.created")
          redirect_to app_term_delivery_organization_academic_period_path(@organization, @academic_period)
        else
          flash.now[:error] = t("term_delivery.academic_periods.messages.create_error")
          render :new, status: :unprocessable_entity
        end
      end

      # GET /app/term_delivery/organizations/:organization_id/academic_periods/:id/edit
      def edit
      end

      # PATCH/PUT /app/term_delivery/organizations/:organization_id/academic_periods/:id
      def update
        if @academic_period.update(academic_period_params)
          flash[:success] = t("term_delivery.academic_periods.messages.updated")
          redirect_to app_term_delivery_organization_academic_period_path(@organization, @academic_period)
        else
          flash.now[:error] = t("term_delivery.academic_periods.messages.update_error")
          render :edit, status: :unprocessable_entity
        end
      end

      # DELETE /app/term_delivery/organizations/:organization_id/academic_periods/:id
      def destroy
        @academic_period.destroy
        flash[:success] = t("term_delivery.academic_periods.messages.deleted")
        redirect_to app_term_delivery_organization_academic_periods_path(@organization)
      rescue ActiveRecord::DeleteRestrictionError
        flash[:error] = t("term_delivery.academic_periods.messages.delete_error")
        redirect_to app_term_delivery_organization_academic_period_path(@organization, @academic_period)
      end

      private

      def set_organization
        @organization = Organization.find(params[:organization_id])
      end

      def set_academic_period
        @academic_period = @organization.academic_periods.find(params[:id])
      end

      def academic_period_params
        params.require(:academic_period).permit(:name, :code, :start_date, :end_date, :status, :description)
      end

      def calculate_statistics
        offerings = @academic_period.course_offerings
        {
          total_offerings: offerings.count,
          with_teacher: offerings.with_teacher.count,
          without_teacher: offerings.without_teacher.count,
          total_capacity: offerings.sum(:capacity) || 0,
          by_modality: offerings.group(:modality).count
        }
      end
    end
  end
end
