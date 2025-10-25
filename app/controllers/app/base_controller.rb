# frozen_string_literal: true

module App
  class BaseController < ApplicationController
    before_action :authenticate_user!
    layout "app"

    private

    # Authorization helper for admin-only actions
    def require_admin!
      unless current_user.admin?
        flash[:error] = "No tienes permisos para realizar esta acción."
        redirect_to app_root_path
      end
    end
  end
end
