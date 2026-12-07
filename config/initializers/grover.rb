# Grover renders resume PDFs through Puppeteer and headless Chrome.
#
# In the Docker image Chrome runs as a non-root user without the kernel
# features its sandbox needs, so GROVER_NO_SANDBOX turns the sandbox off
# there. Only our own resume HTML is rendered, never arbitrary URLs.
Grover.configure do |config|
  launch_args = [ "--disable-dev-shm-usage" ]
  launch_args << "--no-sandbox" if ENV["GROVER_NO_SANDBOX"] == "true"

  config.options = {
    launch_args: launch_args,
    executable_path: ENV["PUPPETEER_EXECUTABLE_PATH"]
  }.compact
end
