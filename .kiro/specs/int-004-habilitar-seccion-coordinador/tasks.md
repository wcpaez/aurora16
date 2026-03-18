# Plan de Implementación

- [X] INT-004-BOLT-001: Crear migración y actualizar modelo User con sistema de roles
  - Crear migración para agregar columna `role` (integer, default: 0, not null)
  - Agregar índice en columna `role` para optimizar consultas
  - Configurar enum en User model con valores profesor (0) y coordinator (1)
  - Agregar métodos helper `coordinator?` y `profesor?`
  - Agregar método `display_role` para mostrar rol en español
  - Agregar scopes `coordinators` y `profesores`
  - Ejecutar migración y verificar que usuarios existentes tengan role=0 (profesor)
  - _Requirements: INT-004-1_

- [x] INT-004-BOLT-002: Crear estructura base del namespace Coordinator
  - Crear directorio `app/controllers/coordinator/`
  - Crear `Coordinator::BaseController` con autenticación y autorización
  - Implementar método `require_coordinator!` con lógica de redirección
  - Implementar método `redirect_to_appropriate_dashboard` para manejar diferentes tipos de usuario
  - Implementar método `log_coordinator_action` para logging de acciones
  - Agregar namespace coordinator en `config/routes.rb` con root
  - _Requirements: INT-004-2_

- [x] INT-004-BOLT-003: Crear Coordinator::DashboardController y vista
  - Crear `Coordinator::DashboardController` heredando de `Coordinator::BaseController`
  - Implementar acción `index` con mensaje de bienvenida
  - Crear directorio `app/views/coordinator/dashboard/`
  - Crear vista `index.html.erb` con estructura de cards placeholder
  - Usar helpers del design system para cards y headings
  - Incluir 4 cards placeholder: Gestión de Períodos, Asignación de Docentes, Reportes, Configuración
  - Agregar mensaje informativo sobre sección en desarrollo
  - _Requirements: INT-004-5_

- [x] INT-004-BOLT-004: Crear layout y navegación para Coordinator
  - Crear `app/views/layouts/coordinator.html.erb` basado en layout app
  - Configurar meta tags, favicon y fonts igual que layout app
  - Configurar body con bg-neutral-50 y estructura main con pt-14
  - Incluir renders de flash_messages y confirm_dialog
  - Crear directorio `app/views/coordinator/shared/`
  - Crear `_navigation.html.erb` reutilizando estructura de app navigation
  - Ajustar logo para apuntar a `coordinator_root_path`
  - Remover course switcher (no aplica para coordinadores)
  - Mantener mismo estilo visual y componentes dropdown
  - _Requirements: INT-004-2, INT-004-5_

- [x] INT-004-BOLT-005: Actualizar navegación de App para mostrar enlace Coordinator
  - Abrir `app/views/app/shared/_navigation.html.erb`
  - Agregar enlace "Coordinación" en menú desktop visible solo si `current_user.coordinator?`
  - Agregar enlace "Coordinación" en menú mobile visible solo si `current_user.coordinator?`
  - Usar mismo estilo visual que otros enlaces de navegación
  - Agregar highlight cuando usuario está en sección coordinator
  - Verificar que enlace NO aparezca para profesores ni admins
  - _Requirements: INT-004-3_

- [ ] INT-004-BOLT-006: Actualizar lógica de authenticated root route
  - Abrir `config/routes.rb`
  - Modificar bloque `authenticated :user` para manejar 3 casos
  - Si user.admin? → redirect a admin_root_path
  - Si user.coordinator? → redirect a coordinator_root_path
  - Caso contrario → redirect a app_root_path (profesor)
  - Usar lambda para evaluar rol dinámicamente
  - _Requirements: INT-004-2, INT-004-4_

- [ ] INT-004-BOLT-007: Actualizar interfaz admin para gestión de roles
- [ ] 7.1 Actualizar vista index de usuarios admin
  - Abrir `app/views/admin/users/index.html.erb`
  - Agregar columna "Rol" en tabla de usuarios
  - Mostrar `user.display_role` para cada usuario
  - Aplicar estilos consistentes con tabla existente
  - _Requirements: INT-004-6_

- [ ] 7.2 Actualizar formulario de edición de usuarios admin
  - Abrir `app/views/admin/users/edit.html.erb`
  - Agregar campo select para role solo si `!@user.admin?`
  - Configurar opciones: Coordinador (coordinator), Profesor (profesor)
  - Usar `input_classes` del design system
  - Agregar texto de ayuda explicando el propósito del rol
  - _Requirements: INT-004-6_

- [ ] 7.3 Actualizar controlador de usuarios admin
  - Abrir `app/controllers/admin/users_controller.rb`
  - Agregar `:role` a `user_params` permitidos
  - Verificar que solo admins puedan cambiar roles (ya cubierto por `require_admin!`)
  - _Requirements: INT-004-6_

- [x] INT-004-BOLT-008: Agregar validaciones y seguridad
  - Abrir `app/models/user.rb`
  - Agregar validación para que role sea requerido para usuarios no-admin
  - Agregar callback para asegurar que admins no tengan role asignado
  - Verificar que enum esté correctamente configurado
  - _Requirements: INT-004-1, INT-004-4_

- [X] INT-004-BOLT-009: Agregar logging de accesos no autorizados
  - Abrir `Coordinator::BaseController`
  - En método `require_coordinator!` agregar logging antes de redirect
  - Incluir información: user_id, email, attempted_path, timestamp
  - Usar Rails.logger.warn para registrar intento no autorizado
  - _Requirements: INT-004-4_

- [x] INT-004-BOLT-010: Escribir tests del modelo User
  - Crear `spec/models/user_spec.rb` o actualizar existente
  - Test: enum role tiene valores correctos (profesor, coordinator)
  - Test: método `coordinator?` retorna true solo para coordinadores no-admin
  - Test: método `profesor?` retorna true solo para profesores no-admin
  - Test: método `display_role` retorna strings correctos en español
  - Test: scope `coordinators` filtra correctamente
  - Test: scope `profesores` filtra correctamente
  - Test: admins ignoran atributo role
  - _Requirements: INT-004-1_

- [ ] INT-004-BOLT-011: Escribir tests de autorización Coordinator
  - Crear `spec/requests/coordinator/dashboard_spec.rb`
  - Test: coordinador puede acceder a coordinator dashboard
  - Test: profesor es redirigido a app_root_path con mensaje de error
  - Test: admin es redirigido a admin_root_path con mensaje de error
  - Test: usuario no autenticado es redirigido a login
  - Test: logging de accesos no autorizados funciona
  - _Requirements: INT-004-2, INT-004-4_

- [ ] INT-004-BOLT-012: Escribir tests de navegación
  - Crear `spec/system/coordinator_navigation_spec.rb` o agregar a existente
  - Test: enlace "Coordinación" visible para coordinadores
  - Test: enlace "Coordinación" NO visible para profesores
  - Test: enlace "Coordinación" NO visible para admins
  - Test: enlace "Coordinación" está highlighted cuando usuario está en sección
  - Test: click en enlace lleva a coordinator dashboard
  - _Requirements: INT-004-3_

- [ ] INT-004-BOLT-013: Escribir tests de gestión de roles en admin
  - Crear `spec/requests/admin/users_spec.rb` o actualizar existente
  - Test: admin puede ver rol de usuarios en index
  - Test: admin puede cambiar rol de usuario regular a coordinator
  - Test: admin puede cambiar rol de usuario regular a profesor
  - Test: campo role NO aparece para usuarios admin
  - Test: cambios de rol persisten correctamente
  - _Requirements: INT-004-6_

- [ ] INT-004-BOLT-014: Escribir tests de authenticated root route
  - Crear `spec/routing/authenticated_root_spec.rb` o agregar a existente
  - Test: admin es redirigido a admin_root_path
  - Test: coordinator es redirigido a coordinator_root_path
  - Test: profesor es redirigido a app_root_path
  - Test: usuario no autenticado es redirigido a login
  - _Requirements: INT-004-2, INT-004-4_
