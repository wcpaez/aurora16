# Aurora16

Aplicación web para gestión curricular y planificación académica de instituciones educativas técnicas.

## Requisitos

* Ruby 3.4.7
* Rails 8.1
* PostgreSQL

## Configuración

```bash
# Instalar dependencias
bundle install

# Crear y configurar base de datos
bin/rails db:create
bin/rails db:migrate
bin/rails db:seed

# Iniciar servidor
bin/rails server
```

## Testing

Aurora16 usa RSpec para pruebas automatizadas. Para ejecutar los tests:

```bash
# Ejecutar todos los tests
bundle exec rspec

# Ejecutar tests específicos
bundle exec rspec spec/models
bundle exec rspec spec/requests
```

Para más información sobre cómo escribir y ejecutar tests, consulta la [Guía de Testing](docs/TESTING.md).

## Deployment

La aplicación usa Kamal para deployment:

```bash
bin/kamal deploy
```
