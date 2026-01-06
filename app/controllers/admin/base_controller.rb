# frozen_string_literal: true

module Admin
  class BaseController < ApplicationController
    before_action :authenticate_user!
    before_action :require_admin!
    layout "admin"

    private

    def require_admin!
      unless current_user&.admin?
        redirect_to root_path
      end
    end

    def log_admin_action
      Rails.logger.info({
        event: "admin_action",
        admin_user_id: current_user.id,
        admin_email: current_user.email,
        action: action_name,
        controller: controller_name,
        timestamp: Time.current.iso8601
      }.to_json)
    end
  end
end
