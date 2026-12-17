Rails.application.routes.draw do
  devise_for :users

  resources :teams, only: %i[index show]
  resources :organizations, only: %i[index show new create] do
    resources :memberships, only: %i[create update destroy]
        resources :audit_logs, only: :index

    resources :projects, only: %i[new create show destroy], shallow: true do
      resources :servers, only: %i[new create show destroy] do
        member do
          post :start
          post :stop
        end
      end
    end
  end

  root "dashboard#index"
end