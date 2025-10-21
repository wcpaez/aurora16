# HighVoltage configuration for static pages
HighVoltage.configure do |config|
  # Set the home page (not used since we have a custom landing page)
  config.home_page = "home"

  # Use root route drawer for clean URLs
  config.route_drawer = HighVoltage::RouteDrawers::Root

  # Disable automatic route generation (we'll configure manually)
  config.routes = false

  # Set the content path for static pages
  config.content_path = "pages/"
end
