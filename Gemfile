source "https://rubygems.org"

# Bundle edge Rails instead: gem "rails", github: "rails/rails", branch: "main"
gem "rails", "~> 8.1"
# The modern asset pipeline for Rails [https://github.com/rails/propshaft]
gem "propshaft"
# Use postgresql as the database for Active Record
gem "pg", "~> 1.1"
# Use the Puma web server [https://github.com/puma/puma]
gem "puma", ">= 5.0"
# Use JavaScript with ESM import maps [https://github.com/rails/importmap-rails]
gem "importmap-rails"
# Hotwire's SPA-like page accelerator [https://turbo.hotwired.dev]
gem "turbo-rails"
# Hotwire's modest JavaScript framework [https://stimulus.hotwired.dev]
gem "stimulus-rails"
# Build JSON APIs with ease [https://github.com/rails/jbuilder]
gem "jbuilder"

# Use Active Model has_secure_password [https://guides.rubyonrails.org/active_model_basics.html#securepassword]
gem "bcrypt", "~> 3.1.22"

# Flexible authentication solution for Rails [https://github.com/heartcombo/devise]
gem "devise"

# OmniAuth Google OAuth2 strategy [https://github.com/zquestz/omniauth-google-oauth2]
gem "omniauth-google-oauth2"
gem "omniauth-rails_csrf_protection"

# Windows does not include zoneinfo files, so bundle the tzinfo-data gem
gem "tzinfo-data", platforms: %i[ windows jruby ]

# Use the database-backed adapters for Rails.cache, Active Job, and Action Cable
gem "solid_cache"
gem "solid_queue"
gem "solid_cable"

# Reduces boot times through caching; required in config/boot.rb
gem "bootsnap", require: false

# Deploy this application anywhere as a Docker container [https://kamal-deploy.org]
gem "kamal", require: false

# Add HTTP asset caching/compression and X-Sendfile acceleration to Puma [https://github.com/basecamp/thruster/]
gem "thruster", require: false

# Use Active Storage variants [https://guides.rubyonrails.org/active_storage_overview.html#transforming-images]
gem "image_processing", "~> 1.2"

# AWS SDK for S3 storage [https://github.com/aws/aws-sdk-ruby]
gem "aws-sdk-s3", require: false

gem "dotenv", groups: [ :development, :test ]

group :development, :test do
  # See https://guides.rubyonrails.org/debugging_rails_applications.html#debugging-with-the-debug-gem
  gem "debug", platforms: %i[ mri windows ], require: "debug/prelude"

  # Static analysis for security vulnerabilities [https://brakemanscanner.org/]
  gem "brakeman", require: false

  # Patch-level verification for bundler [https://github.com/rubysec/bundler-audit]
  gem "bundler-audit", require: false

  # Omakase Ruby styling [https://github.com/rails/rubocop-rails-omakase/]
  gem "rubocop-rails-omakase", require: false
  gem "byebug"

  # Testing framework [https://rspec.info]
  gem "rspec-rails"

  # Test data generation [https://github.com/thoughtbot/factory_bot_rails]
  gem "factory_bot_rails"

  # FFaker for realistic test data [https://github.com/ffaker/ffaker]
  gem "ffaker"
end

group :test do
  # Rails-specific matchers [https://github.com/thoughtbot/shoulda-matchers]
  gem "shoulda-matchers"
end

group :development do
  # Use console on exceptions pages [https://github.com/rails/web-console]
  gem "web-console"

  # Preview email in the browser instead of sending [https://github.com/fgrehm/letter_opener_web]
  gem "letter_opener_web"
end

gem "tailwindcss-rails", "~> 4.3"

# Static page management [https://github.com/thoughtbot/high_voltage]
gem "high_voltage"

# Error tracking and performance monitoring [https://sentry.io]
gem "sentry-ruby"
gem "sentry-rails"

# LLM integration for AI-powered features [https://github.com/crmne/ruby_llm]
gem "ruby_llm"

# Markdown rendering [https://github.com/vmg/redcarpet]
gem "redcarpet"

# Mission Control for Solid Queue [https://github.com/rails/mission_control-jobs]
gem "mission_control-jobs"

# Excel file processing [https://github.com/roo-rb/roo]
gem "roo", "~> 2.10"
gem "csv" # Required by roo in Ruby 3.4+
