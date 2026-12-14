Rails.application.routes.draw do
  # NotionのAPI設計に合わせて、認証系のURLを /api/v1/users 配下にする。
  # path: を使うとURLだけが変わり、current_user などのヘルパー名は変わらない。
  devise_for :users, path: "api/v1/users", controllers: {
    registrations: "users/registrations",
    sessions: "users/sessions",
  }

  if Rails.env.development? || Rails.env.test?
    namespace :dev do
      get "auth_checks", to: "auth_checks#show"
    end
  end


  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Defines the root path route ("/")
  # root "posts#index"
end
