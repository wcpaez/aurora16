# frozen_string_literal: true

module App
  class BaseController < ApplicationController
    before_action :authenticate_user!
    layout "app"
  end
end
