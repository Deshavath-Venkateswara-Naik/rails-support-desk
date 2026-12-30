Rails.application.routes.draw do
  resource :session   #resource singular because a user can only have one session at a time so no ID required
  resources :passwords, param: :token #resource plural because a user can have multiple password reset requests, param: :token allows us to use the token
  resources :tickets, only: %i[index show new create] do #resource plural because a user can have multiple tickets, only index, show, new and create actions are allowed here %i is a shorthand for an array of symbols
    resource :claim, only: %i[create destroy] # claim / release
    resource :status, only: :update           # next status, or reopen
    resources :comments, only: :create
  end
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  root "tickets#index"
end
