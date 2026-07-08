Rails.application.routes.draw do
  get 'password_resets/new'
  get 'password_resets/edit'
  get '/help', to: 'static_pages#help'
  get '/about', to: 'static_pages#about'
  get '/contact', to: 'static_pages#contact'
  get '/signup', to: 'users#new'
  get '/login', to: 'sessions#new'
  get 'up' => 'rails/health#show', as: :rails_health_check

  get 'service-worker' => 'rails/pwa#service_worker', as: :pwa_service_worker
  get 'manifest' => 'rails/pwa#manifest', as: :pwa_manifest

  # Defines the root path route ('/')
  root 'static_pages#home'
  post '/login', to: 'sessions#create'
  delete '/logout', to: 'sessions#destroy'

  resources :users do
    member do
      get :following, :followers
      patch :toggle_status
    end
  end
  resources :account_activations, only: %i[ edit ]
  resources :password_resets, only: %i[ new create edit update ]
  resources :microposts, only: %i[ create destroy edit update] do
    resources :likes, only: %i[ create ]
  end
  resources :likes, only: %i[ destroy ]
  resources :relationships, only: %i[ create destroy ]
end
