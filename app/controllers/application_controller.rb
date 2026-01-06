class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Use custom layout for Devise controllers
  layout :layout_by_resource

  # Customize Devise redirect paths
  def after_sign_in_path_for(resource)
    stored_location_for(resource) || default_path_for(resource)
  end

  def after_sign_out_path_for(resource_or_scope)
    root_path
  end

  def after_sign_up_path_for(resource)
    root_path
  end

  private

  def default_path_for(resource)
    return app_root_path unless resource.is_a?(User)

    if resource.last_active_course&.active?
      app_course_path(resource.last_active_course)
    else
      app_root_path
    end
  end

  def layout_by_resource
    if devise_controller?
      "devise"
    else
      "application"
    end
  end
end
