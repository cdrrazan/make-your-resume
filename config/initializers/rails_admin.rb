# RailsAdmin dashboard, mounted at /myc-adminit (see config/routes.rb).
RailsAdmin.config do |config|
  # JavaScript comes from config/importmap.rails_admin.rb; CSS from dartsass.
  config.asset_source = :importmap

  # Devise sign-in is required, and only admins get in. The route is also
  # wrapped in an admin-only constraint, so this is a second line of defence.
  config.authenticate_with do
    warden.authenticate! scope: :user
  end
  config.current_user_method(&:current_user)
  config.authorize_with do
    redirect_to main_app.root_path, alert: "You're not allowed to open the admin dashboard." unless current_user&.admin?
  end

  config.actions do
    dashboard
    index
    new
    export
    bulk_delete
    show
    edit
    delete
    show_in_app
  end
end
