# Technology Stack

## Core Framework
- **Rails**: 8.1
- **Ruby**: 3.4.7
- **Database**: PostgreSQL with pg gem

## Frontend Stack
- **Asset Pipeline**: Propshaft (modern Rails asset pipeline)
- **JavaScript**: Import maps with ESM modules
- **CSS**: Tailwind CSS 4.3 with custom design system
- **Hotwire**: Turbo Rails + Stimulus for SPA-like experience
- **PWA**: Service worker and manifest support

## Authentication
- **Devise**: Flexible authentication with confirmable
- **OmniAuth**: Google OAuth2 integration
- **Authorization**: Role-based (admin flag on User model)

## Design System (Aurora16)
- **Design Tokens**: Defined in `config/design_tokens.rb` and `app/assets/tailwind/application.css`
- **Helper Methods**: `app/helpers/design_system_helper.rb` provides utility methods for components
- **Style**: Neo-Academia Institucional - Clean, minimal design inspired by Notion/Linear
- **Color Palette**:
  - Primary: Negro/Graphite institucional (slate scale, primary-900 #0f172a)
  - AI Accent: Morado exclusivo para IA (ai-500 #8627e5)
  - Secondary: Slate para elementos secundarios (secondary-600 #475569)
  - Neutral: Pure slate scale (50-950)
  - Semantic colors: success (green), warning (yellow), error (red), info (cyan)
- **Typography**:
  - Serif: Merriweather (títulos institucionales)
  - Sans: Inter (UI y cuerpo)
  - Mono: JetBrains Mono, Fira Code
- **Components**: Buttons, Cards, Inputs, Modals, Badges, Alerts
- **Spacing**: 8px grid system
- **Shadows**: Flat 2.0 style (soft and subtle)
- **Effects**: AI glow, gradients (aurora, cosmic, learning, magical)
- **Accessibility**: WCAG compliant, reduced motion support

## Background Processing & Infrastructure
- **Job Queue**: Solid Queue (database-backed)
- **Caching**: Solid Cache (database-backed)
- **WebSockets**: Solid Cable (database-backed)
- **Web Server**: Puma
- **HTTP Acceleration**: Thruster
- **Job Monitoring**: Mission Control Jobs

## Real-time Updates (Turbo Streams)
- **Approach**: Use Turbo Streams for all real-time UI updates
- **No custom ActionCable channels**: Turbo handles WebSocket subscriptions automatically
- **No JavaScript consumer setup**: `turbo-rails` includes everything needed
- **Server broadcasts**: Use `Turbo::StreamsChannel.broadcast_*` methods
- **View subscriptions**: Use `turbo_stream_from @model` helper in views
- **Signed streams**: Turbo uses signed stream names for security (no manual auth needed)

## Storage
- **Active Storage**: For file uploads
- **AWS S3**: Cloud storage backend (aws-sdk-s3)
- **Image Processing**: image_processing gem

## AI & LLM
- **Ruby LLM**: LLM integration for AI-powered features (syllabus generation)

## Document Processing
- **Roo**: Excel file processing (.xlsx, .xls)
- **CSV**: CSV file processing (required by roo in Ruby 3.4+)
- **Redcarpet**: Markdown rendering

## Monitoring & Error Tracking
- **Sentry**: Error tracking and performance monitoring (sentry-ruby, sentry-rails)

## Email
- **Letter Opener Web**: Email preview in development

## Static Pages
- **High Voltage**: Static page management

## Internationalization (i18n)
- **Idioma único**: Español (es) - NO generar traducciones en inglés
- **Archivo de locales**: `config/locales/es.yml` (único archivo a modificar)
- **Default Locale**: `:es` configurado en `config/application.rb`
- **Timezone**: Lima (America/Lima)
- **IMPORTANTE**: Al agregar nuevas traducciones, solo agregar al archivo `es.yml`. No crear ni modificar archivos `en.yml`.

## Development & Deployment
- **Containerization**: Docker with multi-stage builds
- **Deployment**: Kamal for container orchestration
- **Environment**: dotenv for local development
- **Code Quality**: RuboCop Rails Omakase, Brakeman security scanner
- **Debugging**: debug gem, byebug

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
