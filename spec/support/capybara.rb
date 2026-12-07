require "capybara/cuprite"

# Headless Chrome for system specs tagged `js: true`. js_errors makes any
# uncaught JavaScript error fail the spec, so broken Stimulus code can't pass.
Capybara.register_driver(:cuprite) do |app|
  Capybara::Cuprite::Driver.new(
    app,
    window_size: [ 1280, 900 ],
    js_errors: true,
    headless: ENV.fetch("HEADLESS", "true") != "false",
    process_timeout: 15,
    timeout: 10,
    # CI containers run Chrome as root, where the sandbox isn't available.
    browser_options: ENV["CI"] ? { "no-sandbox" => nil } : {}
  )
end

# System specs default to Capybara's rack_test driver: fast, no browser.
RSpec.configure do |config|
  config.before(:each, type: :system) do
    driven_by :rack_test
  end

  config.before(:each, type: :system, js: true) do
    driven_by :cuprite
  end
end
