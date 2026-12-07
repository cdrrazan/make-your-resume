# frozen_string_literal: true

# Base class for mailers. No app-specific mailers exist yet; Devise sends
# its own emails.
class ApplicationMailer < ActionMailer::Base
  # Same sender as Devise; set MAILER_SENDER in production.
  default from: ENV.fetch("MAILER_SENDER", "no-reply@localhost")
  layout "mailer"
end
