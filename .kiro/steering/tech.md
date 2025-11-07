# Technology Stack

## Core Framework
- **Rails**: 8.0.3
- **Ruby**: 3.4.7
- **Database**: PostgreSQL with pg gem

## Frontend Stack
- **Asset Pipeline**: Propshaft (modern Rails asset pipeline)
- **JavaScript**: Import maps with ESM modules
- **CSS**: Tailwind CSS 4.3 with custom design system
- **Hotwire**: Turbo Rails + Stimulus for SPA-like experience
- **PWA**: Service worker and manifest support

## Design System (Aurora16)
- **Design Tokens**: Defined in `config/design_tokens.rb` and `app/assets/tailwind/application.css`
- **Helper Methods**: `app/helpers/design_system_helper.rb` provides utility methods for components
- **Color Palette**:
  - Primary: Aurora Purple (#8627e5)
  - Secondary: Cyan (#06b6d4)
  - Semantic colors: success, warning, error, info
  - Neutral: Pure grayscale (50-950)
- **Typography**:
  - Primary: Inter (body text)
  - Heading: Plus Jakarta Sans (headings)
  - Mono: JetBrains Mono, Fira Code (code)
- **Components**: Buttons, Cards, Inputs, Modals, Badges, Alerts
- **Magical Effects**: Gradients (aurora, cosmic, learning, magical), glows, animations
- **Spacing**: 8px grid system
- **Accessibility**: WCAG compliant, reduced motion support

## Background Processing & Infrastructure
- **Job Queue**: Solid Queue (database-backed)
- **Caching**: Solid Cache (database-backed)
- **WebSockets**: Solid Cable (database-backed)
- **Web Server**: Puma

## Internationalization (i18n)
- **Primary Language**: Spanish (es)
- **Locale Files**: `config/locales/es.yml` (primary), `config/locales/en.yml` (fallback)
- **Default Locale**: `:es` configured in `config/application.rb`
- **Date/Time Formats**: Spanish formats defined in `config/locales/es.yml`
- **Translation Keys**: All user-facing text must use i18n keys with Spanish translations
- **Naming Convention**: Use descriptive keys like `page_titles.curriculum_management.organizations.index`

## Development & Deployment
- **Containerization**: Docker with multi-stage builds
- **Deployment**: Kamal for container orchestration
- **Environment**: dotenv for local development
- **Code Quality**: RuboCop Rails Omakase, Brakeman security scanner

## Common Commands

### Development
```bash
# Setup
bundle install
bin/rails db:create db:migrate db:seed

# Start server
bin/rails server

# Console
bin/rails console

# Database console
bin/rails dbconsole
```

### Testing & Quality
```bash
# Run security scan
bundle exec brakeman

# Run linter
bundle exec rubocop

# Debug mode available via debug gem
```

### Deployment
```bash
# Deploy with Kamal
bin/kamal deploy

# Check deployment status
bin/kamal app logs

# Access production console
bin/kamal console

# Access production shell
bin/kamal shell
```

### Database Operations
```bash
# Multiple database support - specify database
bin/rails db:migrate:queue    # Queue database
bin/rails db:migrate:cable    # Cable database
bin/rails db:migrate:cache    # Cache database (production only)
```
