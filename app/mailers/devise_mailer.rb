# frozen_string_literal: true

class DeviseMailer < Devise::Mailer
  helper :application
  include Devise::Controllers::UrlHelpers
  default template_path: "devise/mailer"
  layout "mailer"

  # Rescue from SMTP errors to prevent them from breaking user registration
  rescue_from Net::SMTPAuthenticationError, Net::SMTPServerBusy, Net::SMTPSyntaxError,
              Net::SMTPFatalError, Net::SMTPUnknownError, EOFError, Net::ReadTimeout,
              Net::OpenTimeout, Errno::ECONNREFUSED, Errno::ETIMEDOUT do |exception|
    # Log the error with details
    Rails.logger.error "Devise email delivery failed: #{exception.class} - #{exception.message}"
    Rails.logger.error "Backtrace: #{exception.backtrace.first(5).join("\n")}"

    # Report to Sentry if available
    if defined?(Sentry)
      Sentry.capture_exception(exception, extra: {
        mailer: self.class.name,
        action: action_name,
        to: message.to,
        subject: message.subject
      })
    end

    # Don't re-raise - allow registration to continue
    # User can request a new confirmation email later
  end
end
