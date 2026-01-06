# frozen_string_literal: true

module App
  class DashboardController < BaseController
    def index
      # Redirect to courses index as per requirement 1.1
      # The courses index serves as the main dashboard for teachers
      redirect_to app_courses_path
    end
  end
end
