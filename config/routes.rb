Rails.application.routes.draw do
  devise_for :users

  resources :teams, only: %i[index show]

  resources :projects, except: :destroy do
    member do
      patch :archive
      patch :unarchive
    end
  end

  resources :audit_logs, only: :index

  root "dashboard#index"
end
