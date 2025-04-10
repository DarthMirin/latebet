Rails.application.routes.draw do
  root "pages#home"  # Главная страница
  get "page", to: "pages#page"  # Страница /page
  get "about", to: "pages#about"  # Страница /about
end