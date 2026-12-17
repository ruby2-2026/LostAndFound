Rails.application.routes.draw do
  resources :items do
    patch :resolve, on: :member
    resources :conversations, only: %i[ new create ]
  end
  resources :conversations, only: %i[ index show ] do
    resources :messages, only: :create
  end
  resources :notifications, only: :index do
    get :summary, on: :collection
  end
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  # root "posts#index"
  # 管理者
  scope "/admin", as: "admin" do
    get "login", to: "admin_sessions#new", as: :login
    post "login", to: "admin_sessions#create"
    delete "logout", to: "admin_sessions#destroy", as: :logout
    get "items", to: "admin_items#index", as: :items
    resource :password, only: %i[ edit update ], controller: "admin_passwords"
  end

  root "items#index"
end
