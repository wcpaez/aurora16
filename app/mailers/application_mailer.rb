# frozen_string_literal: true

class ApplicationMailer < ActionMailer::Base
  default from: "Aurora16 <noreply@aurora16.app>"
  layout "mailer"

  # Rescue from SMTP errors to prevent them from breaking the application
  rescue_from Net::SMTPAuthenticationError, Net::SMTPServerBusy, Net::SMTPSyntaxError,
              Net::SMTPFatalError, Net::SMTPUnknownError, EOFError, Net::ReadTimeout do |exception|
    # Log the error
    Rails.logger.error "Email delivery failed: #{exception.class} - #{exception.message}"
    Rails.logger.error exception.backtrace.join("\n")

    # Report to Sentry if available
    Sentry.capture_exception(exception) if defined?(Sentry)

    # Don't re-raise the exception - allow the request to continue
    # The email will be retried by Solid Queue if it's a background job
  end
end
