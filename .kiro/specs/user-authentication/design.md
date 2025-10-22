# Design Document

## Overview

This document outlines the technical design for implementing a comprehensive user authentication system in Aurora16 using Devise with Google OAuth integration. The system will provide secure, user-friendly authentication with email verification for traditional signups and seamless Google OAuth integration. All UI components will follow the Aurora16 Design System with centered, beautifully designed forms.

## Architecture

### High-Level Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                      User Interface Layer                    │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐      │
│  │ Registration │  │    Login     │  │   Password   │      │
│  │     Form     │  │     Form     │  │    Reset     │      │
│  └──────────────┘  └──────────────┘  └──────────────┘      │
│         │                  │                  │              │
│         └──────────────────┴──────────────────┘              │
│                            │                                 │
└────────────────────────────┼─────────────────────────────────┘
                             │
┌────────────────────────────┼─────────────────────────────────┐
│                   Authentication Layer                       │
│  ┌──────────────────────────────────────────────────────┐   │
│  │              Devise Controllers                       │   │
│  │  • RegistrationsController (custom)                  │   │
│  │  • SessionsController (custom)                       │   │
│  │  • PasswordsController (custom)                      │   │
│  │  • ConfirmationsController (custom)                  │   │
│  │  • OmniauthCallbacksController                       │   │
│  └──────────────────────────────────────────────────────┘   │
│                            │                                 │
└────────────────────────────┼─────────────────────────────────┘
                             │
┌────────────────────────────┼─────────────────────────────────┐
│                      Service Layer                           │
│  ┌──────────────────────────────────────────────────────┐   │
│  │  • EmailVerificationService                          │   │
│  │  • OAuthProviderService                              │   │
│  │  • SessionManagementService                          │   │
│  └──────────────────────────────────────────────────────┘   │
└────────────────────────────┼─────────────────────────────────┘
                             │
┌────────────────────────────┼─────────────────────────────────┐
│                       Data Layer                             │
│  ┌──────────────────────────────────────────────────────┐   │
│  │                    User Model                         │   │
│  │  • email (string, unique, indexed)                   │   │
│  │  • encrypted_password (string)                       │   │
│  │  • confirmed_at (datetime)                           │   │
│  │  • confirmation_token (string, indexed)              │   │
│  │  • provider (string) - 'email' or 'google'           │   │
│  │  • uid (string) - OAuth provider ID                  │   │
│  │  • remember_created_at (datetime)                    │   │
│  │  • reset_password_token (string, indexed)            │   │
│  │  • reset_password_sent_at (datetime)                 │   │
│  └──────────────────────────────────────────────────────┘   │
└──────────────────────────────────────────────────────────────┘
```

### Technology Stack

- **Authentication Framework**: Devise 4.9+
- **OAuth Integration**: OmniAuth + omniauth-google-oauth2
- **Email Delivery**: Action Mailer with configured SMTP
- **Session Storage**: Encrypted cookies with Rails session store
- **Security**: bcrypt for password hashing, CSRF protection, rate limiting

## Components and Interfaces

### 1. User Model

**File**: `app/models/user.rb`

```ruby
class User < ApplicationRecord
  # Devise modules
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable,
         :confirmable, :omniauthable, omniauth_providers: [:google_oauth2]

  # Validations
  validates :email, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :password, length: { minimum: 8 }, if: :password_required?

  # OAuth integration
  def self.from_omniauth(auth)
    where(provider: auth.provider, uid: auth.uid).first_or_create do |user|
      user.email = auth.info.email
      user.password = Devise.friendly_token[0, 20]
      user.skip_confirmation! # Google users are pre-verified
    end
  end

  # Check if user signed up with OAuth
  def oauth_user?
    provider.present? && provider != 'email'
  end

  private

  def password_required?
    !persisted? || !password.nil? || !password_confirmation.nil?
  end
end
```

### 2. Custom Devise Controllers

**Note**: We will use Devise's default controllers for most functionality. Only customize when absolutely necessary.

#### OmniAuth Callbacks Controller (Required for Google OAuth)

**File**: `app/controllers/users/omniauth_callbacks_controller.rb`

```ruby
class Users::OmniauthCallbacksController < Devise::OmniauthCallbacksController
  skip_before_action :verify_authenticity_token, only: [:google_oauth2]

  def google_oauth2
    @user = User.from_omniauth(request.env['omniauth.auth'])

    if @user.persisted?
      sign_in_and_redirect @user, event: :authentication
      set_flash_message(:notice, :success, kind: 'Google') if is_navigational_format?
    else
      session['devise.google_data'] = request.env['omniauth.auth'].except(:extra)
      redirect_to new_user_registration_url, alert: @user.errors.full_messages.join("\n")
    end
  end

  def failure
    redirect_to root_path, alert: 'Error al autenticar con Google. Por favor intenta de nuevo.'
  end
end
```

#### Application Controller (for redirect paths)

**File**: `app/controllers/application_controller.rb`

```ruby
class ApplicationController < ActionController::Base
  # Customize Devise redirect paths
  def after_sign_in_path_for(resource)
    stored_location_for(resource) || root_path
  end

  def after_sign_out_path_for(resource_or_scope)
    root_path
  end

  def after_sign_up_path_for(resource)
    root_path
  end
end
```

**All other Devise controllers will use default behavior.**

### 3. Authentication Views

All authentication views will be customized to use the Aurora16 Design System with centered layouts.

#### Base Layout Structure

```erb
<div class="min-h-screen bg-gradient-to-b from-black via-neutral-900 to-purple-900 flex items-center justify-center py-12 px-4 sm:px-6 lg:px-8">
  <div class="max-w-md w-full space-y-8">
    <!-- Logo -->
    <div class="text-center">
      <%= link_to root_path do %>
        <%= render 'shared/logo', context: :auth, size: :lg %>
      <% end %>
    </div>

    <!-- Card with form -->
    <div class="<%= card_classes(variant: :default, padding: :xl, shadow: :xl) %> backdrop-blur-sm bg-white/95">
      <!-- Form content -->
    </div>
  </div>
</div>
```

#### Registration Form

**File**: `app/views/devise/registrations/new.html.erb`

Key elements:
- Centered card layout with Aurora16 styling
- Email input with validation states
- Password input with strength indicator
- Password confirmation input
- "Continue with Google" button (magical variant)
- Terms and privacy policy links
- Link to sign in for existing users

#### Login Form

**File**: `app/views/devise/sessions/new.html.erb`

Key elements:
- Centered card layout
- Email and password inputs
- "Remember me" checkbox
- "Forgot password?" link
- "Continue with Google" button
- Link to registration for new users

#### Password Reset Forms

**Files**: 
- `app/views/devise/passwords/new.html.erb` (request reset)
- `app/views/devise/passwords/edit.html.erb` (set new password)

Key elements:
- Centered card layout
- Email input (for request)
- New password and confirmation (for reset)
- Clear instructions and feedback

### 4. Navigation Integration

**File**: `app/views/shared/_navigation.html.erb` (modifications)

```erb
<!-- Desktop navigation - authenticated state -->
<% if user_signed_in? %>
  <div class="flex items-center space-x-4">
    <span class="text-white"><%= current_user.email %></span>
    <%= link_to "Cerrar Sesión", destroy_user_session_path, method: :delete,
        class: button_classes(variant: :outline, size: :sm) + ' text-white border-white' %>
  </div>
<% else %>
  <%= link_to "Ingresa", new_user_session_path,
      class: button_classes(variant: :white, size: :md) + ' uppercase' %>
<% end %>
```

### 5. Hero Section Integration

**File**: `app/views/pages/home.html.erb` (modifications)

```erb
<!-- CTA buttons - conditional based on authentication -->
<div class="flex flex-col sm:flex-row gap-4">
  <% if user_signed_in? %>
    <%= link_to "Ir al Dashboard", dashboard_path,
        class: button_classes(variant: :primary, size: :lg, magical: true) + ' animate-magical-pulse' %>
  <% else %>
    <%= link_to "Empieza Ahora", new_user_registration_path,
        class: button_classes(variant: :primary, size: :lg, magical: true) + ' animate-magical-pulse' %>
    <%= link_to "Ingresa", new_user_session_path,
        class: button_classes(variant: :outline, size: :lg) + ' text-white border-white hover:bg-white hover:text-primary-600 transition-magical' %>
  <% end %>
</div>
```

## Data Models

### User Table Schema

```ruby
create_table "users", force: :cascade do |t|
  # Devise database_authenticatable
  t.string :email, null: false, default: ""
  t.string :encrypted_password, null: false, default: ""

  # Devise recoverable
  t.string :reset_password_token
  t.datetime :reset_password_sent_at

  # Devise rememberable
  t.datetime :remember_created_at

  # Devise confirmable
  t.string :confirmation_token
  t.datetime :confirmed_at
  t.datetime :confirmation_sent_at
  t.string :unconfirmed_email

  # OmniAuth
  t.string :provider
  t.string :uid

  # Additional fields
  t.string :name
  
  t.timestamps

  # Indexes
  t.index :email, unique: true
  t.index :reset_password_token, unique: true
  t.index :confirmation_token, unique: true
  t.index [:provider, :uid], unique: true
end
```

## Error Handling

### Validation Errors

All validation errors will be displayed inline using the Aurora16 Design System error states:

```erb
<% if resource.errors[:email].any? %>
  <div class="text-error-600 text-sm mt-1">
    <%= resource.errors[:email].first %>
  </div>
<% end %>
```

### Flash Messages

Flash messages will be styled using Aurora16 components:

```erb
<% if flash[:notice] %>
  <div class="<%= card_classes(variant: :success, padding: :md) %> mb-4">
    <%= flash[:notice] %>
  </div>
<% end %>

<% if flash[:alert] %>
  <div class="<%= card_classes(variant: :error, padding: :md) %> mb-4">
    <%= flash[:alert] %>
  </div>
<% end %>
```

### OAuth Errors

OAuth errors will be caught and displayed with helpful messages:

- Connection failures: "No se pudo conectar con Google. Verifica tu conexión."
- Authorization denied: "Autenticación cancelada. Puedes intentar de nuevo."
- Invalid credentials: "Credenciales inválidas. Por favor intenta de nuevo."

## Security Considerations

### Password Security

- Minimum 8 characters enforced
- bcrypt hashing with cost factor 12
- Password strength indicator in UI
- Secure password reset tokens with 2-hour expiration

### Session Security

- Encrypted session cookies
- CSRF protection enabled
- Secure flag on cookies in production
- HttpOnly flag to prevent XSS
- SameSite attribute set to Lax

### Rate Limiting

Implement rate limiting on authentication endpoints:

```ruby
# config/initializers/rack_attack.rb
Rack::Attack.throttle('login/ip', limit: 5, period: 60.seconds) do |req|
  req.ip if req.path == '/users/sign_in' && req.post?
end

Rack::Attack.throttle('signup/ip', limit: 3, period: 300.seconds) do |req|
  req.ip if req.path == '/users' && req.post?
end
```

### OAuth Security

- State parameter validation
- Nonce verification
- Secure token storage
- HTTPS enforcement in production

## Email Configuration

### Email Templates

All emails will be styled with Aurora16 branding:

**Confirmation Email** (`app/views/devise/mailer/confirmation_instructions.html.erb`):
- Aurora16 logo
- Clear call-to-action button
- Magical gradient styling
- Helpful instructions

**Password Reset Email** (`app/views/devise/mailer/reset_password_instructions.html.erb`):
- Security notice
- Time-limited reset link
- Alternative contact information

### SMTP Configuration

```ruby
# config/environments/production.rb
config.action_mailer.delivery_method = :smtp
config.action_mailer.smtp_settings = {
  address: ENV['SMTP_ADDRESS'],
  port: ENV['SMTP_PORT'],
  domain: ENV['SMTP_DOMAIN'],
  user_name: ENV['SMTP_USERNAME'],
  password: ENV['SMTP_PASSWORD'],
  authentication: 'plain',
  enable_starttls_auto: true
}
```

## Testing Strategy

### Unit Tests

Test coverage for:
- User model validations
- OAuth user creation
- Password requirements
- Email uniqueness

### Integration Tests

Test coverage for:
- Registration flow (email/password)
- Login flow (email/password)
- Google OAuth flow
- Email verification flow
- Password reset flow
- Session persistence

### System Tests

End-to-end tests for:
- Complete registration and verification
- Login and logout
- Google OAuth integration
- Password reset process
- Navigation integration
- Responsive design on mobile/tablet/desktop

### Security Tests

- CSRF protection
- SQL injection prevention
- XSS prevention
- Rate limiting effectiveness
- Session hijacking prevention

## Configuration Files

### Devise Initializer

**File**: `config/initializers/devise.rb`

Key configurations:
- Mailer sender: 'noreply@aurora16.com'
- Password length: 8..128
- Confirmation timeout: 3 days
- Reset password timeout: 2 hours
- Remember me duration: 2 weeks
- OmniAuth providers configuration

### OmniAuth Configuration

```ruby
# config/initializers/devise.rb
config.omniauth :google_oauth2,
  ENV['GOOGLE_CLIENT_ID'],
  ENV['GOOGLE_CLIENT_SECRET'],
  {
    scope: 'email,profile',
    prompt: 'select_account',
    image_aspect_ratio: 'square',
    image_size: 50
  }
```

### Routes Configuration

**File**: `config/routes.rb`

```ruby
# Use Devise defaults, only customize OmniAuth callbacks
devise_for :users, controllers: {
  omniauth_callbacks: 'users/omniauth_callbacks'
}

# Authenticated root (optional - can redirect to dashboard later)
authenticated :user do
  root to: 'pages#home', as: :authenticated_root
end

# Public root
root to: 'pages#home'
```

## Internationalization

All authentication messages will support Spanish (primary) and English:

**File**: `config/locales/devise.es.yml`

Key translations:
- Registration messages
- Login messages
- Error messages
- Email subjects and content
- Flash messages

## Performance Considerations

### Database Indexes

- Email (unique index)
- Reset password token (unique index)
- Confirmation token (unique index)
- Provider + UID (composite unique index)

### Caching

- Session data cached in Solid Cache
- OAuth tokens cached temporarily
- User lookup optimization with indexes

### Asset Optimization

- Authentication page assets precompiled
- Google OAuth button assets lazy-loaded
- Minimal JavaScript for authentication forms

## Deployment Considerations

### Environment Variables

Required environment variables:
- `GOOGLE_CLIENT_ID`
- `GOOGLE_CLIENT_SECRET`
- `SMTP_ADDRESS`
- `SMTP_PORT`
- `SMTP_DOMAIN`
- `SMTP_USERNAME`
- `SMTP_PASSWORD`
- `SECRET_KEY_BASE`

### Database Migrations

Migration order:
1. Create users table with Devise fields
2. Add OmniAuth fields (provider, uid)
3. Add indexes for performance
4. Add any custom fields (name, etc.)

### SSL/TLS

- Force SSL in production
- Secure cookies enabled
- HSTS headers configured

## Accessibility

All authentication forms will be WCAG 2.1 AA compliant:

- Proper label associations
- ARIA attributes for error messages
- Keyboard navigation support
- Focus indicators
- Screen reader announcements
- Color contrast compliance
- Reduced motion support

## Monitoring and Logging

### Authentication Events

Log the following events:
- Successful registrations
- Failed registration attempts
- Successful logins
- Failed login attempts
- Password reset requests
- Email verification completions
- OAuth authentication attempts

### Metrics

Track:
- Registration conversion rate
- Email verification rate
- OAuth vs email/password ratio
- Failed login attempts per IP
- Password reset frequency

## Future Enhancements

Potential future additions:
- Two-factor authentication (2FA)
- Social login with additional providers (Facebook, Apple)
- Magic link authentication
- Passwordless authentication
- Account deletion and data export
- Login activity history
- Suspicious activity alerts
