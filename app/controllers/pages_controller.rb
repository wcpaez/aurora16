# frozen_string_literal: true

class PagesController < ApplicationController
  # Allow all browsers for public landing page (for better accessibility)
  # Temporarily disabled due to Rails 8.1 bug with allow_browser
  # allow_browser versions: :all

  def home
    # SEO data will be set in the view
  end
end
