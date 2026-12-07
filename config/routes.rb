Rails.application.routes.draw do
  root "static_pages#about"

  devise_for :users

  # RailsAdmin is only reachable by signed-in admins; everyone else gets a 404.
  authenticated :user, ->(user) { user.admin? } do
    mount RailsAdmin::Engine => "/myc-adminit", as: "rails_admin"
  end

  resources :resumes
  get "my_cv" => "resumes#show"
  get "about" => "static_pages#about"
  get "contact" => "static_pages#contact"

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check
end
