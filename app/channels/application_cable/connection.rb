# frozen_string_literal: true

# Action Cable base classes. The app doesn't use any channels yet.
module ApplicationCable
  # Base Action Cable connection. It doesn't identify the user.
  class Connection < ActionCable::Connection::Base
  end
end
