Rails.application.routes.draw do
  # Devise routes with OmniAuth callbacks
  devise_for :users, controllers: {
    omniauth_callbacks: "users/omniauth_callbacks"
  }

  # Letter Opener Web for development email preview
  mount LetterOpenerWeb::Engine, at: "/letter_opener" if Rails.env.development?

  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up", to: "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # HighVoltage static pages
  get "/terms", to: "high_voltage/pages#show", id: "terms", as: :terms
  get "/privacy", to: "high_voltage/pages#show", id: "privacy", as: :privacy

  # Design system routes
  get "design-system", to: "design_system#index", as: :design_system_root
  get "design-system/buttons", to: "design_system#buttons", as: :design_system_buttons
  get "design-system/inputs", to: "design_system#inputs", as: :design_system_inputs
  get "design-system/cards", to: "design_system#cards", as: :design_system_cards
  get "design-system/modals", to: "design_system#modals", as: :design_system_modals
  get "design-system/typography", to: "design_system#typography", as: :design_system_typography
  get "design-system/components", to: "design_system#components", as: :design_system_components

  # Trust institutional pages
  scope :confianza, as: :trust do
    get 'cumplimiento', to: 'trust#cumplimiento', as: :cumplimiento
    get 'gobernanza', to: 'trust#gobernanza', as: :gobernanza
    get 'acreditacion', to: 'trust#acreditacion', as: :acreditacion
  end

  # App namespace for authenticated users
  namespace :app do
    root to: "dashboard#index"

    # Curriculum Management
    namespace :curriculum_management do
      resources :organizations
      resources :academic_programs
      resources :curriculum_plans do
        resources :modular_certifications, except: [ :index, :show ]
      end
      resources :modular_certifications, only: [] do
        resources :didactic_units, except: [ :index, :show ]
      end
    end
  end

  # Root routes - authenticated users go to dashboard, others to landing page
  authenticated :user do
    root to: "app/dashboard#index", as: :authenticated_root
  end
  
  unauthenticated do
    root to: "pages#home", as: :unauthenticated_root
  end
end
