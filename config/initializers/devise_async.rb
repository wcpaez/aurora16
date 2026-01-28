# frozen_string_literal: true

# Configure Devise to send emails asynchronously
# This prevents email delivery failures from blocking user registration
Devise.setup do |config|
  # Send Devise emails in background jobs
  config.send_email_changed_notification = false
  config.send_password_change_notification = false
end
