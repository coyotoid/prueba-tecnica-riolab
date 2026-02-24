Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  resource :session
  resources :passwords, param: :token

  resource :registration, only: %i[new create]

  root "home#index"

  namespace :admin do
    resources :quizzes do
      member do
        patch :publish
      end
      resources :questions, except: %i[index]
    end
    root "quizzes#index"
  end

  namespace :player do
    resources :quizzes, only: %i[index show] do
      resources :attempts, only: %i[create]
    end
    resources :attempts, only: %i[show] do
      member do
        patch :submit
      end
    end
    root "quizzes#index"
  end

  namespace :api do
    namespace :v1 do
      resource :session, only: %i[create destroy]
      resources :quizzes, only: %i[index show create update] do
        member do
          patch :publish
        end
        resources :questions, only: %i[create update destroy]
        resources :attempts, only: %i[create], controller: "attempts"
      end

      resources :attempts, only: %i[show] do
        member do
          patch :submit
        end
      end
    end
  end
end
