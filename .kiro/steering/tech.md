# Technology Stack

## Core Framework
- **Rails**: 8.0.3
- **Ruby**: 3.4.7
- **Database**: PostgreSQL with pg gem

## Frontend Stack
- **Asset Pipeline**: Propshaft (modern Rails asset pipeline)
- **JavaScript**: Import maps with ESM modules
- **CSS**: Standard Rails asset pipeline
- **Hotwire**: Turbo Rails + Stimulus for SPA-like experience
- **PWA**: Service worker and manifest support

## Background Processing & Infrastructure
- **Job Queue**: Solid Queue (database-backed)
- **Caching**: Solid Cache (database-backed)
- **WebSockets**: Solid Cable (database-backed)
- **Web Server**: Puma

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
