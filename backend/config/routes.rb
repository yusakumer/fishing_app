Rails.application.routes.draw do
  devise_for :users, path: "api/v1/users", controllers: {
    registrations: "users/registrations",
    sessions: "users/sessions",
    passwords: "users/passwords",
  }

  if Rails.env.development? || Rails.env.test?
    namespace :dev do
      get "auth_checks", to: "auth_checks#show"
    end
  end

  get "/api/v1/users/me", to: "profiles#show"
  patch "/api/v1/users/me", to: "profiles#update"
  get "/api/v1/users/me/photo", to: "profiles#photo", as: :profile_photo, defaults: { format: :json }, format: false
  get "/api/v1/prefectures", to: "prefectures#index", defaults: { format: :json }, format: false


  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Defines the root path route ("/")
  # root "posts#index"
end
