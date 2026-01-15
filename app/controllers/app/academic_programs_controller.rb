# frozen_string_literal: true

module App
  class AcademicProgramsController < BaseController
    def show
      @academic_program = AcademicProgram.find(params[:id])
      @organization = @academic_program.organization
      @curriculum_plans = @academic_program.curriculum_plans.order(created_at: :desc)
    end
  end
end
