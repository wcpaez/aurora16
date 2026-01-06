# frozen_string_literal: true

module Admin
  module CurriculumManagement
    class BaseController < Admin::BaseController
      before_action :log_admin_action, only: [ :create, :update, :destroy ]
    end
  end
end
