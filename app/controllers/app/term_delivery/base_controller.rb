# frozen_string_literal: true

module App
  module TermDelivery
    class BaseController < App::BaseController
      before_action :require_admin!, except: [ :index, :show ]
      before_action :log_admin_action, only: [ :create, :update, :destroy ]

      private

      def require_admin!
        unless current_user.admin?
          flash[:error] = "Acceso denegado. Se requieren privilegios de administrador."
          redirect_to app_root_path
        end
      end

      def log_admin_action
        Rails.logger.info({
          event: "term_delivery_action",
          admin_user_id: current_user.id,
          admin_email: current_user.email,
          action: action_name,
          controller: controller_name,
          timestamp: Time.current.iso8601
        }.to_json)
      end
    end
  end
end
