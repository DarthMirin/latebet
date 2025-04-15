# config/routes.rb
Rails.application.routes.draw do
  root "pages#home"

  resources :sessions, only: [:new, :create, :destroy]
  get "/sessions", to: redirect("/sessions/new")

  resources :users do
    get :logs, on: :collection
  end

  get "/home", to: "pages#home"
  get "/index", to: "pages#index"
  get "/about", to: "pages#about"
end