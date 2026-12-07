# Devise sign-in helpers (sign_in / sign_out) for request and system specs.
RSpec.configure do |config|
  config.include Devise::Test::IntegrationHelpers, type: :request
  config.include Devise::Test::IntegrationHelpers, type: :system
end
