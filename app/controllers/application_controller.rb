class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  # Temporarily disabled due to Rails 8.1 bug with allow_browser
  # allow_browser versions: :modern

  # Use custom layout for Devise controllers
  layout :layout_by_resource

  # Customize Devise redirect paths
  def after_sign_in_path_for(resource)
    stored_location_for(resource) || app_root_path
  end

  def after_sign_out_path_for(resource_or_scope)
    root_path
  end

  def after_sign_up_path_for(resource)
    root_path
  end

  private

  def layout_by_resource
    if devise_controller?
      "devise"
    else
      "application"
    end
  end
end
