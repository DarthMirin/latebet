Rails.application.routes.draw do
  root "pages#home"

  resources :events, only: [ :index, :show, :new, :create, :edit, :update, :destroy ]
  resources :narrators, only: [ :index, :new, :create, :edit, :update, :destroy ]

  get "/login", to: "sessions#new", as: :new_session
  post "/login", to: "sessions#create"
  delete "/logout", to: "sessions#destroy", as: :session
  get "/sessions", to: redirect("/login")

  resources :users, only: [ :index, :new, :create, :edit, :update, :destroy ] do
    get :logs, on: :collection, as: :logs
  end

  get "/home", to: "pages#home"
  get "/about", to: "pages#about"
end
