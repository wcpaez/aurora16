# frozen_string_literal: true

module App
  module TermDelivery
    class CourseOfferingsController < BaseController
      before_action :set_academic_period
      before_action :set_course_offering, only: [ :show, :edit, :update, :destroy ]

      # GET /app/term_delivery/academic_periods/:academic_period_id/course_offerings
      def index
        @course_offerings = @academic_period.course_offerings
          .includes(didactic_unit: [ :modular_certification, :curriculum_plan ])
          .includes(:teaching_assignment)
        @offerings_by_certification = group_offerings_by_certification
      end

      # GET /app/term_delivery/academic_periods/:academic_period_id/course_offerings/:id
      def show
      end

      # GET /app/term_delivery/academic_periods/:academic_period_id/course_offerings/new
      def new
        @course_offering = @academic_period.course_offerings.build
        @available_didactic_units = available_didactic_units
      end

      # POST /app/term_delivery/academic_periods/:academic_period_id/course_offerings
      def create
        @course_offering = @academic_period.course_offerings.build(course_offering_params)

        if @course_offering.save
          flash[:success] = t("term_delivery.course_offerings.messages.created")
          redirect_to app_term_delivery_academic_period_course_offering_path(@academic_period, @course_offering)
        else
          flash.now[:error] = t("term_delivery.course_offerings.messages.create_error")
          @available_didactic_units = available_didactic_units
          render :new, status: :unprocessable_entity
        end
      end

      # GET /app/term_delivery/academic_periods/:academic_period_id/course_offerings/:id/edit
      def edit
        @available_didactic_units = available_didactic_units
      end

      # PATCH/PUT /app/term_delivery/academic_periods/:academic_period_id/course_offerings/:id
      def update
        if @course_offering.update(course_offering_params)
          flash[:success] = t("term_delivery.course_offerings.messages.updated")
          redirect_to app_term_delivery_academic_period_course_offering_path(@academic_period, @course_offering)
        else
          flash.now[:error] = t("term_delivery.course_offerings.messages.update_error")
          @available_didactic_units = available_didactic_units
          render :edit, status: :unprocessable_entity
        end
      end

      # DELETE /app/term_delivery/academic_periods/:academic_period_id/course_offerings/:id
      def destroy
        if @course_offering.teaching_assignment.present?
          flash[:error] = t("term_delivery.course_offerings.messages.delete_error_assignment")
          redirect_to app_term_delivery_academic_period_course_offering_path(@academic_period, @course_offering)
        else
          @course_offering.destroy
          flash[:success] = t("term_delivery.course_offerings.messages.deleted")
          redirect_to app_term_delivery_academic_period_course_offerings_path(@academic_period)
        end
      end

      private

      def set_academic_period
        @academic_period = AcademicPeriod.find(params[:academic_period_id])
        @organization = @academic_period.organization
      end

      def set_course_offering
        @course_offering = @academic_period.course_offerings.find(params[:id])
      end

      def course_offering_params
        params.require(:course_offering).permit(:didactic_unit_id, :section_code, :capacity, :modality)
      end

      def available_didactic_units
        DidacticUnit
          .joins(curriculum_plan: { academic_program: :organization })
          .where(organizations: { id: @academic_period.organization_id })
          .where(curriculum_plans: { active: true })
          .includes(:modular_certification, :curriculum_plan)
          .order("curriculum_plans.name, modular_certifications.position, didactic_units.code")
      end

      def group_offerings_by_certification
        @course_offerings.group_by do |offering|
          offering.didactic_unit.modular_certification
        end.sort_by { |cert, _| cert&.position || 0 }
      end
    end
  end
end
