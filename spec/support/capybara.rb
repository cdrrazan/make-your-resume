# System specs run in Capybara's rack_test driver: fast, no browser needed.
RSpec.configure do |config|
  config.before(:each, type: :system) do
    driven_by :rack_test
  end
end
