# frozen_string_literal: true

# Base class for mailers. No app-specific mailers exist yet; Devise sends
# its own emails.
class ApplicationMailer < ActionMailer::Base
  default from: "from@example.com"
  layout "mailer"
end
