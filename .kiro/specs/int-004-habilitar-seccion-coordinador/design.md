# Design Document

## Overview

Este documento describe el diseño técnico para implementar una sección exclusiva para el rol Coordinador en Aurora16. La solución introduce un sistema de roles para usuarios regulares (no-admin) que permite diferenciar entre coordinadores y profesores, donde cada rol tiene acceso a secciones específicas de la aplicación.

La implementación sigue el patrón arquitectónico existente de namespaces separados (Admin, App) y agrega un nuevo namespace Coordinator con su propia estructura de controladores, vistas y layout. El diseño prioriza la reutilización de componentes visuales existentes para mantener consistencia con la zona App actual.

**Decisiones clave:**
- Sistema de roles mediante enum en User model (solo para usuarios regulares)
- Namespace Coordinator separado siguiendo el patrón de Admin y App
- Reutilización completa del design system Aurora16
- Control de acceso a nivel de controlador con before_action
- Layout dedicado que hereda estilos de App

## Architecture

### High-Level Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                        Aurora16 App                          │
├─────────────────────────────────────────────────────────────┤
│                                                               │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐      │
│  │    Admin     │  │ Coordinator  │  │     App      │      │
│  │  Namespace   │  │  Namespace   │  │  Namespace   │      │
│  │              │  │   (NUEVO)    │  │              │      │
│  │  - Full      │  │  - Coord     │  │  - Courses   │      │
│  │    access    │  │    features  │  │  - Syllabus  │      │
│  │  - Users     │  │  - Dashboard │  │  - Dashboard │      │
│  │  - Curriculum│  │              │  │              │      │
│  └──────────────┘  └──────────────┘  └──────────────┘      │
│         ▲                 ▲                  ▲               │
│         │                 │                  │               │
│         └─────────────────┴──────────────────┘               │
│                           │                                   │
│                    ┌──────▼──────┐                           │
│                    │  User Model │                           │
│                    │             │                           │
│                    │  - admin    │ (boolean)                 │
│                    │  - role     │ (enum: coordinator/       │
│                    │             │  profesor, for regular    │
│                    │             │  users only)              │
│                    └─────────────┘                           │
│                                                               │
└─────────────────────────────────────────────────────────────┘
```

### Role System Logic

```
User Authentication Flow:

1. User logs in (Devise)
2. Check user.admin?
   ├─ YES → Redirect to admin_root_path
   └─ NO  → Check user.role
            ├─ coordinator → Access to coordinator_root_path
            └─ profesor    → Access to app_root_path (default)

Authorization Flow:

Coordinator Namespace:
- before_action :authenticate_user!
- before_action :require_coordinator!
- Layout: coordinator

App Namespace:
- before_action :authenticate_user!
- Layout: app

Admin Namespace:
- before_action :authenticate_user!
- before_action :require_admin!
- Layout: admin
```

## Components and Interfaces

### 1. User Model Enhancement

**File:** `app/models/user.rb`

**Changes:**
- Add `role` enum attribute (integer column)
- Add role helper methods
- Add role scopes
- Update validations

**Interface:**
```ruby
class User < ApplicationRecord
  # Existing code...

  # Role enum (only for regular users, not admins)
  enum role: {
    profesor: 0,      # Default role
    coordinator: 1    # New coordinator role
  }

  # Scopes
  scope :coordinators, -> { where(role: :coordinator) }
  scope :profesores, -> { where(role: :profesor) }

  # Helper methods
  def coordinator?
    !admin? && role == "coordinator"
  end

  def profesor?
    !admin? && role == "profesor"
  end

  def display_role
    return "Administrador" if admin?
    role == "coordinator" ? "Coordinador" : "Profesor"
  end
end
```

### 2. Database Migration

**File:** `db/migrate/YYYYMMDDHHMMSS_add_role_to_users.rb`

```ruby
class AddRoleToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :role, :integer, default: 0, null: false
    add_index :users, :role

    # Set existing non-admin users to profesor role
    reversible do |dir|
      dir.up do
        User.where(admin: false).update_all(role: 0)
      end
    end
  end
end
```

### 3. Coordinator Namespace Structure

**Directory Structure:**
```
app/
├── controllers/
│   └── coordinator/
│       ├── base_controller.rb
│       └── dashboard_controller.rb
├── views/
│   ├── coordinator/
│   │   ├── dashboard/
│   │   │   └── index.html.erb
│   │   └── shared/
│   │       └── _navigation.html.erb
│   └── layouts/
│       └── coordinator.html.erb
```

### 4. Coordinator Base Controller

**File:** `app/controllers/coordinator/base_controller.rb`

```ruby
module Coordinator
  class BaseController < ApplicationController
    before_action :authenticate_user!
    before_action :require_coordinator!
    layout "coordinator"

    private

    def require_coordinator!
      unless current_user&.coordinator?
        flash[:error] = "No tienes permisos para acceder a esta sección."
        redirect_to_appropriate_dashboard
      end
    end

    def redirect_to_appropriate_dashboard
      if current_user&.admin?
        redirect_to admin_root_path
      else
        redirect_to app_root_path
      end
    end

    def log_coordinator_action
      Rails.logger.info({
        event: "coordinator_action",
        user_id: current_user.id,
        user_email: current_user.email,
        action: action_name,
        controller: controller_name,
        timestamp: Time.current.iso8601
      }.to_json)
    end
  end
end
```

### 5. Coordinator Dashboard Controller

**File:** `app/controllers/coordinator/dashboard_controller.rb`

```ruby
module Coordinator
  class DashboardController < BaseController
    def index
      # Placeholder for future coordinator-specific data
      @welcome_message = "Bienvenido a la sección de Coordinación"
    end
  end
end
```

### 6. Routes Configuration

**File:** `config/routes.rb`

**Addition:**
```ruby
# Coordinator namespace for coordinator role users
namespace :coordinator do
  root to: "dashboard#index"
  # Future coordinator routes will be added here
end

# Update authenticated root to handle coordinator role
authenticated :user do
  root to: ->(request) {
    user = request.env['warden'].user
    if user.admin?
      redirect_to admin_root_path
    elsif user.coordinator?
      redirect_to coordinator_root_path
    else
      redirect_to app_root_path
    end
  }, as: :authenticated_root
end
```

### 7. Coordinator Layout

**File:** `app/views/layouts/coordinator.html.erb`

```erb
<!DOCTYPE html>
<html lang="<%= I18n.locale %>">
  <head>
    <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=5.0">
    <%= csrf_meta_tags %>
    <%= csp_meta_tag %>

    <title><%= content_for?(:title) ? "#{content_for(:title)} | Aurora16" : "Aurora16 - Coordinación" %></title>

    <%= favicon_link_tag "icon.png", rel: "icon", type: "image/png" %>
    <%= favicon_link_tag "icon.png", rel: "apple-touch-icon" %>

    <%= yield :head %>

    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@300;400;500;600;700;800;900&family=Inter:wght@300;400;500;600;700;800;900&family=JetBrains+Mono:wght@400;500;600;700&display=swap" rel="stylesheet">

    <%= stylesheet_link_tag :app, "data-turbo-track": "reload" %>
    <%= javascript_importmap_tags %>
  </head>

  <body class="bg-neutral-50">
    <%= render 'coordinator/shared/navigation' %>
    <%= render 'shared/flash_messages' %>

    <main class="pt-14">
      <%= yield %>
    </main>

    <%= render 'shared/confirm_dialog' %>
  </body>
</html>
```

### 8. Coordinator Navigation

**File:** `app/views/coordinator/shared/_navigation.html.erb`

Reutiliza la estructura de `app/views/app/shared/_navigation.html.erb` con ajustes mínimos:
- Logo apunta a `coordinator_root_path`
- Sin course switcher (no aplica para coordinadores)
- Mismo estilo visual y componentes

### 9. Coordinator Dashboard View

**File:** `app/views/coordinator/dashboard/index.html.erb`

```erb
<% content_for :title, 'Dashboard de Coordinación' %>

<div class="min-h-screen bg-app-bg">
  <div class="mx-auto max-w-6xl px-4 md:px-6 py-8">
    <div class="mb-8">
      <h1 class="<%= heading_classes(level: 1) %>">Coordinación Académica</h1>
      <p class="text-neutral-500 mt-2">Gestiona y supervisa la planificación académica</p>
    </div>

    <%# Placeholder cards for future functionality %>
    <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
      <div class="<%= card_classes(padding: :lg, shadow: :sm) %>">
        <div class="flex items-center gap-4">
          <div class="w-12 h-12 rounded-xl bg-neutral-100 flex items-center justify-center">
            <svg class="w-6 h-6 text-neutral-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="1.5" d="M9 5H7a2 2 0 00-2 2v12a2 2 0 002 2h10a2 2 0 002-2V7a2 2 0 00-2-2h-2M9 5a2 2 0 002 2h2a2 2 0 002-2M9 5a2 2 0 012-2h2a2 2 0 012 2"></path>
            </svg>
          </div>
          <div>
            <h3 class="font-semibold text-neutral-900">Gestión de Períodos</h3>
            <p class="text-sm text-neutral-400">Próximamente</p>
          </div>
        </div>
      </div>

      <div class="<%= card_classes(padding: :lg, shadow: :sm) %>">
        <div class="flex items-center gap-4">
          <div class="w-12 h-12 rounded-xl bg-neutral-100 flex items-center justify-center">
            <svg class="w-6 h-6 text-neutral-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="1.5" d="M17 20h5v-2a3 3 0 00-5.356-1.857M17 20H7m10 0v-2c0-.656-.126-1.283-.356-1.857M7 20H2v-2a3 3 0 015.356-1.857M7 20v-2c0-.656.126-1.283.356-1.857m0 0a5.002 5.002 0 019.288 0M15 7a3 3 0 11-6 0 3 3 0 016 0zm6 3a2 2 0 11-4 0 2 2 0 014 0zM7 10a2 2 0 11-4 0 2 2 0 014 0z"></path>
            </svg>
          </div>
          <div>
            <h3 class="font-semibold text-neutral-900">Asignación de Docentes</h3>
            <p class="text-sm text-neutral-400">Próximamente</p>
          </div>
        </div>
      </div>

      <div class="<%= card_classes(padding: :lg, shadow: :sm) %>">
        <div class="flex items-center gap-4">
          <div class="w-12 h-12 rounded-xl bg-neutral-100 flex items-center justify-center">
            <svg class="w-6 h-6 text-neutral-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="1.5" d="M9 19v-6a2 2 0 00-2-2H5a2 2 0 00-2 2v6a2 2 0 002 2h2a2 2 0 002-2zm0 0V9a2 2 0 012-2h2a2 2 0 012 2v10m-6 0a2 2 0 002 2h2a2 2 0 002-2m0 0V5a2 2 0 012-2h2a2 2 0 012 2v14a2 2 0 01-2 2h-2a2 2 0 01-2-2z"></path>
            </svg>
          </div>
          <div>
            <h3 class="font-semibold text-neutral-900">Reportes</h3>
            <p class="text-sm text-neutral-400">Próximamente</p>
          </div>
        </div>
      </div>

      <div class="<%= card_classes(padding: :lg, shadow: :sm) %>">
        <div class="flex items-center gap-4">
          <div class="w-12 h-12 rounded-xl bg-neutral-100 flex items-center justify-center">
            <svg class="w-6 h-6 text-neutral-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="1.5" d="M10.325 4.317c.426-1.756 2.924-1.756 3.35 0a1.724 1.724 0 002.573 1.066c1.543-.94 3.31.826 2.37 2.37a1.724 1.724 0 001.065 2.572c1.756.426 1.756 2.924 0 3.35a1.724 1.724 0 00-1.066 2.573c.94 1.543-.826 3.31-2.37 2.37a1.724 1.724 0 00-2.572 1.065c-.426 1.756-2.924 1.756-3.35 0a1.724 1.724 0 00-2.573-1.066c-1.543.94-3.31-.826-2.37-2.37a1.724 1.724 0 00-1.065-2.572c-1.756-.426-1.756-2.924 0-3.35a1.724 1.724 0 001.066-2.573c-.94-1.543.826-3.31 2.37-2.37.996.608 2.296.07 2.572-1.065z"></path>
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="1.5" d="M15 12a3 3 0 11-6 0 3 3 0 016 0z"></path>
            </svg>
          </div>
          <div>
            <h3 class="font-semibold text-neutral-900">Configuración</h3>
            <p class="text-sm text-neutral-400">Próximamente</p>
          </div>
        </div>
      </div>
    </div>

    <%# Info message %>
    <div class="mt-8 <%= card_classes(padding: :md, shadow: :sm) %> bg-info-50 border-info-200">
      <div class="flex gap-3">
        <svg class="w-5 h-5 text-info-600 flex-shrink-0 mt-0.5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
          <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M13 16h-1v-4h-1m1-4h.01M21 12a9 9 0 11-18 0 9 9 0 0118 0z"></path>
        </svg>
        <div>
          <h4 class="font-medium text-info-900 mb-1">Sección en desarrollo</h4>
          <p class="text-sm text-info-700">Esta sección está preparada para incorporar funcionalidades específicas de coordinación académica. Las tarjetas mostradas representan áreas de funcionalidad que se implementarán próximamente.</p>
        </div>
      </div>
    </div>
  </div>
</div>
```

### 10. Admin Users Interface Updates

**File:** `app/views/admin/users/index.html.erb`

**Addition:** Display role column in users table

**File:** `app/views/admin/users/edit.html.erb`

**Addition:** Role selection field (only for non-admin users)

```erb
<% unless @user.admin? %>
  <div class="mb-4">
    <%= form.label :role, "Rol", class: "block text-sm font-medium text-neutral-700 mb-2" %>
    <%= form.select :role,
        User.roles.keys.map { |role| [role == "coordinator" ? "Coordinador" : "Profesor", role] },
        {},
        class: input_classes(size: :md) %>
    <p class="mt-1 text-sm text-neutral-500">Define el tipo de acceso del usuario</p>
  </div>
<% end %>
```

**File:** `app/controllers/admin/users_controller.rb`

**Update:** Add role to permitted params

```ruby
def user_params
  params.require(:user).permit(:first_name, :last_name, :active_courses_limit, :access_expires_at, :role)
end
```

## Data Models

### User Model Schema

**Existing columns:**
- `id` (bigint, primary key)
- `email` (string, unique, not null)
- `encrypted_password` (string, not null)
- `admin` (boolean, default: false)
- `first_name`, `last_name` (string)
- `active_courses_limit` (integer, default: 1)
- `access_expires_at` (datetime)
- ... (other Devise columns)

**New column:**
- `role` (integer, default: 0, not null) - Enum: 0=profesor, 1=coordinator

**Indexes:**
- Add index on `role` for efficient queries

### Role Logic

```
User Types:
1. Admin (admin = true)
   - Full system access
   - Access to admin namespace
   - Role attribute ignored

2. Coordinator (admin = false, role = 1)
   - Access to coordinator namespace
   - Future: coordination-specific features

3. Profesor (admin = false, role = 0) [DEFAULT]
   - Access to app namespace
   - Course and syllabus management
```

## Error Handling

### Authorization Errors

**Scenario:** User without coordinator role tries to access coordinator routes

**Handling:**
1. `require_coordinator!` before_action catches unauthorized access
2. Flash error message: "No tienes permisos para acceder a esta sección."
3. Redirect to appropriate dashboard based on user type:
   - Admin → `admin_root_path`
   - Regular user → `app_root_path`
4. Log unauthorized access attempt

**Scenario:** Coordinator tries to access app namespace features

**Handling:**
- Allow access (coordinators can also manage courses if needed)
- Future: May restrict based on business rules

### Navigation Errors

**Scenario:** User manually types coordinator URL

**Handling:**
- Same as authorization errors above
- Controller-level protection ensures security

### Role Assignment Errors

**Scenario:** Admin tries to assign role to another admin

**Handling:**
- UI: Hide role field for admin users
- Backend: Ignore role changes for admin users (validation)

## Testing Strategy

### Unit Tests

**User Model Tests** (`spec/models/user_spec.rb`):
- Test role enum values
- Test `coordinator?` and `profesor?` methods
- Test `display_role` method
- Test role scopes (coordinators, profesores)
- Test that admin users ignore role attribute

**Controller Tests**:
- Test `require_coordinator!` authorization
- Test redirect logic for different user types
- Test logging of coordinator actions

### Integration Tests

**Coordinator Access Tests** (`spec/requests/coordinator/dashboard_spec.rb`):
- Test coordinator can access coordinator dashboard
- Test profesor cannot access coordinator dashboard
- Test admin cannot access coordinator dashboard
- Test proper redirects for unauthorized access

**Navigation Tests**:
- Test coordinator link appears for coordinators
- Test coordinator link hidden for profesores
- Test coordinator link hidden for admins

**Admin Role Management Tests** (`spec/requests/admin/users_spec.rb`):
- Test admin can change user role
- Test role field hidden for admin users
- Test role changes persist correctly

## Dependencies

### Gems
No new gems required. Uses existing Rails 8.1 functionality:
- ActiveRecord enums
- Devise for authentication
- Existing design system helpers

### Database
- Single migration to add `role` column to `users` table
- Index on `role` column for performance

### Assets
- Reuses existing Tailwind CSS and design system
- Reuses existing JavaScript controllers (Stimulus)
- No new asset compilation required

## Documentation Structure

### Code Documentation

**Files to document:**
1. `app/models/user.rb` - Add comments explaining role system
2. `app/controllers/coordinator/base_controller.rb` - Document authorization flow
3. Migration file - Document role enum values

### User Documentation

**Admin Guide** (to be created in future):
- How to assign coordinator role to users
- Explanation of role differences

**Coordinator Guide** (to be created in future):
- Overview of coordinator section
- Placeholder for future features

## Implementation Phases

### Phase 1: Database and Model (Foundation)
- Create migration for role column
- Update User model with enum and methods
- Add role scopes
- Write model tests

### Phase 2: Coordinator Namespace (Structure)
- Create coordinator namespace in routes
- Create Coordinator::BaseController with authorization
- Create Coordinator::DashboardController
- Create coordinator layout
- Write controller tests

### Phase 3: Views and Navigation (UI)
- Create coordinator dashboard view
- Create coordinator navigation partial
- Update app navigation to show coordinator link conditionally
- Update authenticated root route logic
- Write integration tests for navigation

### Phase 4: Admin Interface (Management)
- Update admin users index to show role
- Update admin users edit form with role selection
- Update users controller to permit role param
- Write admin integration tests

### Phase 5: Testing and Documentation (Quality)
- Complete test coverage
- Add inline code documentation
- Update README if needed
- Manual testing of all flows

## Rationale for Key Decisions

### Decision 1: Enum for Role vs Boolean Flags

**Chosen:** Enum with values (profesor, coordinator)

**Rationale:**
- Scalable: Easy to add more roles in future (e.g., director, secretaria)
- Clear: Single source of truth for user role
- Efficient: Integer storage, indexed for fast queries
- Rails-native: Leverages ActiveRecord enum functionality

**Alternatives considered:**
- Multiple boolean flags (coordinator, profesor) - Rejected: Not scalable, can have conflicting states
- String column - Rejected: Less efficient, no type safety

### Decision 2: Separate Namespace vs Shared App Namespace

**Chosen:** Separate Coordinator namespace

**Rationale:**
- Clear separation of concerns
- Independent authorization logic
- Easier to extend with coordinator-specific features
- Follows existing pattern (Admin, App namespaces)
- Prevents feature collision between roles

**Alternatives considered:**
- Shared App namespace with conditional rendering - Rejected: Complex authorization logic, harder to maintain

### Decision 3: Role Only for Regular Users

**Chosen:** Admin users don't have roles, role attribute only applies to regular users

**Rationale:**
- Admins have full access regardless of role
- Simplifies authorization logic (admin check first, then role check)
- Matches business logic: admins are a separate category
- Prevents confusion about admin "role"

**Alternatives considered:**
- Admin as a role value - Rejected: Mixing authorization levels, more complex logic

### Decision 4: Reuse App Layout Structure

**Chosen:** Create dedicated coordinator layout that mirrors app layout

**Rationale:**
- Visual consistency across user-facing sections
- Easier maintenance (similar structure)
- Familiar UX for users switching between roles
- Allows future customization if needed

**Alternatives considered:**
- Completely custom layout - Rejected: Unnecessary work, breaks consistency
- Shared layout with conditionals - Rejected: Complex, harder to customize per namespace

### Decision 5: Placeholder Dashboard Content

**Chosen:** Show placeholder cards with "Próximamente" labels

**Rationale:**
- Communicates future functionality areas
- Provides visual structure for testing
- Sets expectations for users
- Easier to replace with real features than starting from blank page

**Alternatives considered:**
- Blank dashboard - Rejected: Looks unfinished, no guidance for future development
- Fake functional features - Rejected: Misleading to users

### Decision 6: Controller-Level Authorization

**Chosen:** Enforce authorization in base controller with before_action

**Rationale:**
- Security: Cannot be bypassed by URL manipulation
- DRY: Single authorization point for entire namespace
- Rails convention: Follows standard Rails authorization pattern
- Testable: Easy to write controller tests

**Alternatives considered:**
- View-level only - Rejected: Not secure, can be bypassed
- Route constraints - Rejected: Less flexible, harder to customize error handling
