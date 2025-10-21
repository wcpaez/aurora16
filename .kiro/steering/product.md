# Product Overview

Aurora16 is a Rails 8 web application built with modern Rails conventions and deployment practices.

## Key Features
- Modern Rails 8 application with Hotwire (Turbo + Stimulus)
- PostgreSQL database with multiple database support (primary, queue, cable, cache)
- Solid Queue for background job processing
- Solid Cache for database-backed caching
- Solid Cable for WebSocket connections
- PWA capabilities with service worker support
- Docker containerization with Kamal deployment

## Architecture
- Monolithic Rails application
- Multi-database setup for separation of concerns
- Background job processing integrated with web server (Solid Queue in Puma)
- Asset pipeline using Propshaft
- Import maps for JavaScript management
