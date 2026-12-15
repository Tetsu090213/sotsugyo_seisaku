Rails.application.routes.draw do
  devise_for :users, skip: :passwords
   get "users/withdraw", to: "users#withdraw", as: :withdraw_user

  root "static_pages#top"
  get "terms", to: "static_pages#terms"
  get "privacy", to: "static_pages#privacy"

  resources :logs, only: %i[index create edit update destroy] do
    collection do
      get :export
    end
  end

  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/*
  get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker
  get "manifest" => "rails/pwa#manifest", as: :pwa_manifest

  # Defines the root path route ("/")
  # root "posts#index"
end
