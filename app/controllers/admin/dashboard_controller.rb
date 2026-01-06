# frozen_string_literal: true

module Admin
  class DashboardController < BaseController
    def index
      @organizations_count = Organization.count
      @academic_programs_count = AcademicProgram.count
      @curriculum_plans_count = CurriculumPlan.count
      @users_count = User.count
    end
  end
end
