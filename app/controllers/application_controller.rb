# frozen_string_literal: true

# Base controller for the app. Every request is protected against CSRF and
# raises on an invalid authenticity token.
class ApplicationController < ActionController::Base
  protect_from_forgery with: :exception
end
