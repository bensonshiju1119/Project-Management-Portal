Rails.application.routes.draw do
  devise_for :users

  resources :teams, only: %i[index show]

  resources :projects, except: :destroy do
    member do
      patch :archive
      patch :unarchive
    end
    resources :tasks, only: %i[new create]
  end

  resources :tasks, only: %i[index show edit update destroy] do
    resources :progress_updates, only: :create
  end

  resources :project_documents, path: "documents" do
    member do
      get :download
    end
  end
  resources :servers

  get "status", to: "status#index"
  get "deadlines", to: "deadlines#index"
  get "team_progress",      to: "team_progress#index"
  get "team_contributions", to: "team_contributions#index"
  resources :audit_logs, only: :index

  root "dashboard#index"
end
