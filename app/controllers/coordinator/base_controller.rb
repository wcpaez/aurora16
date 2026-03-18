# frozen_string_literal: true

module Coordinator
  # Base controller for coordinator namespace
  # Provides authentication and authorization for coordinator role users
  class BaseController < ApplicationController
    before_action :authenticate_user!
    before_action :require_coordinator!
    layout "coordinator"

    private

    # Ensures only users with coordinator role can access coordinator routes
    # Redirects unauthorized users to appropriate dashboard with error message
    def require_coordinator!
      unless current_user&.coordinator?
        log_unauthorized_access
        flash[:error] = "No tienes permisos para acceder a esta sección."
        redirect_to_appropriate_dashboard
      end
    end

    # Redirects users to their appropriate dashboard based on role
    # - Admins → admin_root_path
    # - Regular users → app_root_path
    def redirect_to_appropriate_dashboard
      if current_user&.admin?
        redirect_to admin_root_path
      else
        redirect_to app_root_path
      end
    end

    # Logs coordinator actions for audit trail
    def log_coordinator_action
      Rails.logger.info({
        event: "coordinator_action",
        user_id: current_user.id,
        user_email: current_user.email,
        action: action_name,
        controller: controller_name,
        timestamp: Time.current.iso8601
      }.to_json)
    end

    # Logs unauthorized access attempts for security monitoring
    def log_unauthorized_access
      Rails.logger.warn({
        event: "unauthorized_coordinator_access",
        user_id: current_user&.id,
        user_email: current_user&.email,
        user_role: current_user&.admin? ? "admin" : "profesor",
        attempted_path: request.fullpath,
        timestamp: Time.current.iso8601
      }.to_json)
    end
  end
end
