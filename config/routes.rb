Rails.application.routes.draw do
  root "home#index"

  # Devise HTML routes
  devise_for :users, path: "auth", controllers: {
    registrations: "users/registrations",
    sessions: "users/sessions"
  }

  namespace :api do
    namespace :v1 do
      # Auth API
      post   "register",       to: "registrations#create"
      post   "login",          to: "sessions#create"
      post   "logout",         to: "sessions#destroy"
      delete "delete_account", to: "users#destroy"

      # Blog API
      resources :posts do
        # nested comments for a post
        resources :comments, only: [:index, :create]

        # /api/v1/posts/search_filter
        collection do
          get :search_filter
        end
      end

      # standalone comment routes
      resources :comments, only: [:show, :update, :destroy]

      # tags + posts under a tag
      resources :tags, only: [:index, :show] do
        member do
          get :posts   # /api/v1/tags/:id/posts
        end
      end
    end
  end
end
