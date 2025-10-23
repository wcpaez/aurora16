# HighVoltage configuration for static pages
HighVoltage.configure do |config|
  # Set the home page
  config.home_page = "home"

  # Use default route drawer (not root) since we define root explicitly in routes.rb
  config.route_drawer = HighVoltage::RouteDrawers::Default

  # Set the content path for static pages
  config.content_path = "pages/"
end
