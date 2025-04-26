Rails.application.routes.draw do
  root to: "events#index"
  resources :events
  resources :users do
    get "logs", on: :collection, as: :logs
    post "grant_event_subscription", on: :member
  end
  resources :narrators
  resource :session, only: [ :new, :create, :destroy ]
  get "/login", to: "sessions#new"
  get "/favicon.ico", to: proc { [ 204, {}, [] ] }
end
