# Implementation Plan

- [X] INT-002-BOLT-001: Agregar Bundler Audit como dependencia
  - Agregar gem `bundler-audit` al grupo `:development, :test` en Gemfile
  - Ejecutar `bundle install` para instalar la gema
  - Verificar instalación ejecutando `bundle exec bundler-audit check --update` localmente
  - _Requirements: INT-002-4_

- [X] INT-002-BOLT-002: Configurar comandos de validación local
- [X] 2.1 Crear binstub para RuboCop
  - Verificar que existe `bin/rubocop` o crearlo
  - Probar ejecución local: `bin/rubocop`
  - _Requirements: INT-002-2_

- [X] 2.2 Crear binstub para RSpec
  - Verificar que existe `bin/rspec` o crearlo
  - Probar ejecución local: `bin/rspec`
  - _Requirements: INT-002-3_

- [X] 2.3 Crear binstub para Brakeman
  - Verificar que existe `bin/brakeman` o crearlo (ya existe según workflow actual)
  - Probar ejecución local: `bin/brakeman`
  - _Requirements: INT-002-4_

- [x] INT-002-BOLT-003: Extender job de security para incluir Bundler Audit
  - Modificar `.github/workflows/ci.yml` en el job `scan_ruby`
  - Agregar step para ejecutar `bundle exec bundler-audit check --update`
  - Configurar el step para fallar el job si se detectan vulnerabilidades
  - _Requirements: INT-002-4, INT-002-5_

- [x] INT-002-BOLT-004: Crear job de tests con RSpec
- [ ] 4.1 Agregar servicio PostgreSQL al workflow
  - Configurar servicio `postgres` con imagen `postgres:18`
  - Definir variables de entorno: POSTGRES_USER, POSTGRES_PASSWORD, POSTGRES_DB
  - Configurar health checks para asegurar que PostgreSQL esté listo
  - _Requirements: INT-002-3, INT-002-5_

- [ ] 4.2 Configurar steps del job de tests
  - Checkout code con `actions/checkout@v4`
  - Setup Ruby con `ruby/setup-ruby@v1` y `bundler-cache: true`
  - Configurar variables de entorno: DATABASE_URL, RAILS_ENV=test
  - Agregar step para preparar base de datos: `bin/rails db:test:prepare`
  - Agregar step para ejecutar tests: `bundle exec rspec`
  - _Requirements: INT-002-3, INT-002-5_

- [ ] INT-002-BOLT-005: Optimizar performance del pipeline
- [ ] 5.1 Verificar configuración de cache
  - Confirmar que todos los jobs usan `bundler-cache: true`
  - Verificar que el cache se está utilizando correctamente en los logs
  - _Requirements: INT-002-7_

- [ ] 5.2 Verificar ejecución paralela de jobs
  - Confirmar que los 4 jobs (lint, test, scan_ruby, scan_js) no tienen dependencias entre sí
  - Verificar en GitHub Actions UI que se ejecutan en paralelo
  - _Requirements: INT-002-7_

- [ ] 5.3 Medir tiempo total de ejecución
  - Ejecutar el workflow completo y medir duración
  - Verificar que el tiempo total sea menor a 10 minutos
  - _Requirements: INT-002-1, INT-002-7_

- [ ] INT-002-BOLT-006: Validar funcionamiento del pipeline
- [ ] 6.1 Test positivo: cambio válido
  - Crear branch de prueba con cambio válido (ej: agregar comentario)
  - Push y verificar que CI pasa (todos los jobs en verde)
  - _Requirements: INT-002-1, INT-002-5, INT-002-6_

- [ ] 6.2 Test negativo: violación de lint
  - Crear branch con violación de RuboCop (ej: línea muy larga)
  - Push y verificar que job `lint` falla
  - Verificar que el error es claro en los logs
  - _Requirements: INT-002-2, INT-002-5, INT-002-6_

- [ ] 6.3 Test negativo: test fallido
  - Crear branch con test que falla (modificar un test existente)
  - Push y verificar que job `test` falla
  - Verificar que el error muestra detalles del test fallido
  - _Requirements: INT-002-3, INT-002-5, INT-002-6_

- [ ] 6.4 Test negativo: vulnerabilidad en dependencias
  - Simular vulnerabilidad (ej: downgrade de una gem a versión vulnerable)
  - Push y verificar que job `scan_ruby` falla
  - Verificar que el error muestra detalles de la vulnerabilidad (CVE)
  - Revertir el cambio después de la prueba
  - _Requirements: INT-002-4, INT-002-5, INT-002-6_

- [ ]* INT-002-BOLT-007: Documentar CI en README
- [ ]* 7.1 Agregar sección de CI/CD al README
  - Crear sección "CI/CD" en README.md
  - Documentar comandos de validación local
  - Explicar el pipeline y sus jobs
  - Incluir badges de status (opcional)
  - _Requirements: INT-002-6_

- [ ]* 7.2 Agregar comentarios al workflow
  - Agregar comentarios descriptivos a cada job en `.github/workflows/ci.yml`
  - Documentar propósito de cada step
  - _Requirements: INT-002-6_

- [ ]* INT-002-BOLT-008: Configurar branch protection rules
- [ ]* 8.1 Habilitar protección en branch main
  - Ir a Settings > Branches en GitHub
  - Agregar regla de protección para `main`
  - Requerir que CI pase antes de merge
  - Requerir que branch esté actualizado antes de merge
  - _Requirements: INT-002-1, INT-002-5_

