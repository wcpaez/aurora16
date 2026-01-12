# frozen_string_literal: true

class AcademicProgramsController < ApplicationController
  def show
    @academic_program = AcademicProgram.includes(:organization, curriculum_plans: :modular_certifications).find(params[:id])
    @active_plan = @academic_program.curriculum_plans.active.first
  end
end
