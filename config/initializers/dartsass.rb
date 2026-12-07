# Dart Sass compiles only RailsAdmin's stylesheet; the app itself uses Tailwind.
# The Sass sources come from the rails_admin npm package in node_modules.
Rails.application.config.dartsass.builds = { "rails_admin.scss" => "rails_admin.css" }
Rails.application.config.dartsass.build_options << "--load-path=node_modules" << "--quiet-deps"
