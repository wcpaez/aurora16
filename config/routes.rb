Rails.application.routes.draw do
  # Devise routes with OmniAuth callbacks
  devise_for :users, controllers: {
    omniauth_callbacks: "users/omniauth_callbacks"
  }

  # Letter Opener Web for development email preview
  mount LetterOpenerWeb::Engine, at: "/letter_opener" if Rails.env.development?
  mount MissionControl::Jobs::Engine, at: "/jobs"


  # Health check
  get "up" => "rails/health#show", as: :rails_health_check

  # Public academic program profile (no auth required)
  resources :academic_programs, only: [ :show ], path: "programas"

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

  # Admin namespace - requires admin role
  namespace :admin do
    root to: "dashboard#index"

    resources :users, only: [ :index, :show, :edit, :update ] do
      resources :payments
    end

    # Curriculum Management
    namespace :curriculum_management do
      resources :organizations
      resources :academic_programs, except: [ :index ]
      resources :curriculum_plans do
        resources :modular_certifications, except: [ :index, :show ] do
          member do
            get :import_units
            post :process_import
          end
        end
      end
      resources :modular_certifications, only: [] do
        resources :didactic_units, except: [ :index, :show ]
      end
    end

    # Term Delivery
    namespace :term_delivery do
      resources :organizations, only: [] do
        resources :academic_periods
      end
      resources :academic_periods, only: [] do
        resources :course_offerings
      end
    end
  end

  # Coordinator namespace for coordinator role users
  namespace :coordinator do
    root to: "dashboard#index"

    # Singular resource for academic program (coordinator has only one)
    resource :academic_program, only: [ :edit, :update ] do
      delete :remove_template
    end

    # Curriculum plans management (no index - shown in dashboard, no destroy - only admin can delete)
    resources :curriculum_plans, except: [ :index, :destroy ] do
      # Modular certifications nested under curriculum plans
      resources :modular_certifications, only: [ :new, :create, :edit, :update, :destroy ]
    end

    # Didactic units nested under modular certifications
    resources :modular_certifications, only: [] do
      resources :didactic_units, only: [ :new, :create, :edit, :update, :destroy ]
    end
  end

  # App namespace for authenticated users (non-admin features)
  namespace :app do
    root to: "dashboard#index"

    resources :academic_programs, only: [ :show ]

    resources :courses, only: [ :index, :show, :new, :create, :destroy ] do
      collection do
        post :set_wizard_step
      end
      member do
        patch :mark_as_finished
      end

      # Syllabus generation (singular resource - one syllabus per course)
      resource :syllabus, only: [ :show, :new, :create ], controller: "syllabus" do
        post :regenerate
        post :finalize
        get :download_document
        patch "sections/:id", to: "syllabus#update_section", as: :update_section
        post "sections/:id/regenerate", to: "syllabus#regenerate_section", as: :regenerate_section
        patch :update_instructor_info
      end

      # Learning sessions nested under weeks
      resources :weeks, only: [] do
        resource :learning_session, only: [ :show, :create ] do
          post :regenerate
          post :finalize
          get :download_document
          patch "sections/:id", to: "learning_sessions#update_section", as: :update_section
          post "sections/:id/regenerate", to: "learning_sessions#regenerate_section", as: :regenerate_section
        end
      end
    end
  end

  # Authenticated root route (for logged-in users)
  authenticated :user do
    root to: "app/dashboard#index", as: :authenticated_root
  end
end
