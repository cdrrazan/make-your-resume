# frozen_string_literal: true

# Abstract base class for every Active Record model in the app.
class ApplicationRecord < ActiveRecord::Base
  self.abstract_class = true
end
