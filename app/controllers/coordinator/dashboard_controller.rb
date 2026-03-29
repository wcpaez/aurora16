# frozen_string_literal: true

module Coordinator
  class DashboardController < BaseController
    def index
      if current_user.has_coordinated_program?
        @academic_program = current_user.coordinated_program
        @curriculum_plans = @academic_program.curriculum_plans
                                             .order(active: :desc, name: :asc)
      end
    end
  end
end
