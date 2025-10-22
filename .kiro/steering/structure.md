# Project Structure

## Standard Rails Organization
This project follows Rails 8 conventions with some modern additions.

### Core Application Structure
```
app/
├── assets/           # Static assets (images, stylesheets)
├── controllers/      # HTTP request handlers
├── helpers/          # View helper methods
├── javascript/       # Stimulus controllers and JS modules
├── jobs/            # Background job classes
├── mailers/         # Email handling
├── models/          # Data models and business logic
└── views/           # Templates and layouts
```

### Configuration & Environment
```
config/
├── environments/    # Environment-specific settings
├── initializers/    # App initialization code
├── locales/         # Internationalization files
├── application.rb   # Main app configuration
├── database.yml     # Multi-database configuration
├── deploy.yml       # Kamal deployment config
└── routes.rb        # URL routing
```

### Database & Migrations
```
db/
├── cable_schema.rb  # Cable database schema
├── cache_schema.rb  # Cache database schema
├── queue_schema.rb  # Queue database schema
└── seeds.rb         # Sample data
```

### Development & Deployment
```
.devcontainer/       # VS Code dev container setup
.kamal/             # Kamal deployment hooks and secrets
bin/                # Executable scripts (rails, kamal, etc)
```

## Key Conventions

### Multi-Database Setup
- **Primary**: Main application data
- **Queue**: Solid Queue job storage
- **Cable**: WebSocket connection data
- **Cache**: Solid Cache storage (production only)

### JavaScript Organization
- Use Stimulus controllers in `app/javascript/controllers/`
- Import maps defined in `config/importmap.rb`
- Follow Rails UJS patterns with Turbo

### Asset Pipeline
- Propshaft handles asset compilation
- Place images in `app/assets/images/`
- CSS in `app/assets/tailwind/` (Tailwind CSS with custom tokens)
- Design tokens defined in `config/design_tokens.rb`

### Design System Structure
```
app/
├── helpers/
│   └── design_system_helper.rb    # Component utility methods
├── views/
│   ├── components/                # Reusable UI components
│   │   ├── buttons/
│   │   ├── cards/
│   │   ├── forms/
│   │   └── _modal.html.erb
│   └── design_system/             # Design system documentation
│       ├── index.html.erb
│       ├── buttons.html.erb
│       ├── inputs.html.erb
│       ├── cards.html.erb
│       └── typography.html.erb
config/
├── design_tokens.rb               # Design token definitions
└── tailwind.config.js             # Tailwind configuration
```

### Environment Variables
- Use `.env` for local development (gitignored)
- Production secrets managed via Kamal secrets
- Database credentials via ENV vars

### Code Style
- Follow RuboCop Rails Omakase rules
- Use Rails conventions for naming and structure
- Security scanning with Brakeman
