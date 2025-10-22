# Implementation Plan

- [x] 1. Install and configure Devise gem
  - Add devise gem to Gemfile and run bundle install
  - Run devise installation generator
  - Configure devise initializer with email settings and password requirements
  - _Requirements: 1.1, 1.2, 2.1, 9.1, 9.3_

- [x] 2. Generate and configure User model with Devise
  - Run devise User model generator with confirmable and omniauthable modules
  - Add provider and uid fields for OAuth to migration
  - Run migration to create users table
  - Configure User model with devise modules (database_authenticatable, registerable, recoverable, rememberable, validatable, confirmable, omniauthable)
  - _Requirements: 1.1, 2.1, 3.1, 9.1, 9.2_

- [-] 3. Add OAuth user creation method to User model
  - Implement `self.from_omniauth(auth)` class method in User model
  - Handle user creation or retrieval based on provider and uid
  - Skip email confirmation for OAuth users
  - Set secure random password for OAuth users
  - _Requirements: 3.2, 3.3, 3.4_

- [ ] 4. Install and configure OmniAuth Google OAuth2
  - Add omniauth-google-oauth2 gem to Gemfile and run bundle install
  - Configure Google OAuth2 provider in devise initializer
  - Add GOOGLE_CLIENT_ID and GOOGLE_CLIENT_SECRET to .env file
  - Configure OAuth scopes and options
  - _Requirements: 3.1, 3.2, 3.5_

- [ ] 5. Create OmniAuth callbacks controller
  - Generate users/omniauth_callbacks_controller.rb
  - Implement google_oauth2 callback action
  - Implement failure callback action
  - Handle user sign in and redirect after OAuth
  - _Requirements: 3.2, 3.3, 3.4_

- [ ] 6. Configure Devise routes
  - Add devise_for :users with omniauth_callbacks controller
  - Configure authenticated root route
  - Keep public root route to pages#home
  - _Requirements: 2.1, 3.1, 5.1, 6.1_

- [ ] 7. Customize redirect paths in ApplicationController
  - Override after_sign_in_path_for to redirect to root_path
  - Override after_sign_out_path_for to redirect to root_path
  - Override after_sign_up_path_for to redirect to root_path
  - _Requirements: 2.2, 3.4, 5.4, 6.2_

- [ ] 8. Generate and customize Devise views
  - Run devise views generator
  - Customize registration form (new.html.erb) with Aurora16 Design System
  - Customize login form (new.html.erb) with Aurora16 Design System
  - Customize password reset request form (new.html.erb) with Aurora16 Design System
  - Customize password reset form (edit.html.erb) with Aurora16 Design System
  - _Requirements: 1.1, 2.1, 4.1, 4.3, 7.1, 7.2, 7.3, 7.4, 7.5_

- [ ] 9. Create centered authentication layout
  - Create shared partial for authentication card wrapper
  - Implement gradient background with Aurora16 colors
  - Add logo at top of authentication forms
  - Ensure responsive design for mobile, tablet, and desktop
  - _Requirements: 7.1, 7.2, 7.5_

- [ ] 10. Add Google OAuth button to authentication forms
  - Create Google sign-in button partial with Aurora16 magical variant
  - Add button to registration form
  - Add button to login form
  - Style button according to design system
  - _Requirements: 3.1, 7.3_

- [ ] 11. Implement form validation and error display
  - Add inline error messages using Aurora16 error state
  - Display validation errors for email, password, and password confirmation
  - Show flash messages with Aurora16 card variants (success, error)
  - Add helpful error messages in Spanish
  - _Requirements: 1.3, 2.4, 10.2, 10.3_

- [ ] 12. Add "Remember Me" checkbox to login form
  - Add remember_me checkbox to login form
  - Style checkbox using Aurora16 form components
  - Configure Devise remember_me duration in initializer
  - _Requirements: 8.1, 8.2_

- [ ] 13. Update navigation bar with authentication links
  - Add conditional logic to show "Ingresa" button when not authenticated
  - Show user email and "Cerrar Sesión" button when authenticated
  - Style buttons using Aurora16 Design System
  - Update mobile navigation with same authentication links
  - _Requirements: 5.1, 5.2, 5.3, 5.4, 5.5_

- [ ] 14. Update hero section with authentication CTAs
  - Change "Empieza Ahora" button to link to registration page when not authenticated
  - Change "Empieza Ahora" button to link to root when authenticated
  - Add secondary "Ingresa" link for existing users
  - Style buttons using magical variant
  - _Requirements: 6.1, 6.2, 6.3, 6.4_

- [ ] 15. Configure email delivery for development and production
  - Configure Action Mailer settings for development (letter_opener or console)
  - Add SMTP configuration for production in environment file
  - Set mailer default from address in devise initializer
  - _Requirements: 1.2, 4.2_

- [ ] 16. Customize Devise email templates
  - Customize confirmation email template with Aurora16 branding
  - Customize password reset email template with Aurora16 branding
  - Add Aurora16 logo to email templates
  - Style email buttons with magical gradient
  - _Requirements: 1.2, 4.2, 10.4_

- [ ] 17. Add Spanish translations for Devise
  - Create config/locales/devise.es.yml file
  - Translate all Devise messages to Spanish
  - Translate flash messages
  - Translate email subjects and content
  - _Requirements: 10.5_

- [ ] 18. Implement security configurations
  - Configure bcrypt cost factor in devise initializer
  - Set password length requirements (minimum 8 characters)
  - Configure confirmation token expiration (3 days)
  - Configure reset password token expiration (2 hours)
  - _Requirements: 4.5, 9.1, 9.3, 9.4_

- [ ] 19. Add database indexes for performance
  - Ensure email has unique index
  - Ensure reset_password_token has unique index
  - Ensure confirmation_token has unique index
  - Add composite unique index on provider and uid
  - _Requirements: 9.1_

- [ ]* 20. Install and configure Rack::Attack for rate limiting
  - Add rack-attack gem to Gemfile and run bundle install
  - Create rack_attack.rb initializer
  - Configure rate limiting for login endpoint (5 attempts per minute)
  - Configure rate limiting for signup endpoint (3 attempts per 5 minutes)
  - _Requirements: 9.5_

- [ ]* 21. Add accessibility attributes to authentication forms
  - Add proper label associations for all inputs
  - Add ARIA attributes for error messages
  - Ensure keyboard navigation works correctly
  - Add focus indicators to all interactive elements
  - Test with screen reader
  - _Requirements: 7.5_

- [ ]* 22. Add loading states to authentication forms
  - Add loading spinner to submit buttons during form submission
  - Disable submit button during processing
  - Show loading state for Google OAuth button
  - _Requirements: 10.1_

- [ ]* 23. Add password strength indicator to registration form
  - Create password strength indicator component
  - Show strength meter below password input
  - Display requirements (minimum 8 characters)
  - Style using Aurora16 colors
  - _Requirements: 9.3_
