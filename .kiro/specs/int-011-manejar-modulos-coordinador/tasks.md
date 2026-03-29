# Implementation Plan

- [x] INT-011-BOLT-001: Configurar rutas anidadas para módulos formativos en namespace coordinador
  - Agregar nested resources en config/routes.rb bajo namespace coordinator
  - Definir only: [:new, :create, :edit, :update, :destroy] para modular_certifications
  - Verificar que las rutas se generen correctamente con rake routes
  - _Requirements: INT-011-5_

- [x] INT-011-BOLT-002: Crear controlador completo de módulos formativos para coordinador
- [ ] 2.1 Crear archivo ModularCertificationsController con estructura completa
  - Crear app/controllers/coordinator/modular_certifications_controller.rb
  - Heredar de Coordinator::BaseController
  - Implementar before_action filters (set_academic_program, validate_coordinator_ownership, set_curriculum_plan, validate_curriculum_plan_ownership, set_modular_certification)
  - Implementar métodos privados de autorización
  - _Requirements: INT-011-5_

- [ ] 2.2 Implementar acciones CRUD completas
  - Implementar new (inicializar @modular_certification con position sugerida)
  - Implementar create (guardar con validación, flash messages, redirect)
  - Implementar edit (@modular_certification ya cargado)
  - Implementar update (actualizar con validación, flash messages, redirect)
  - Implementar destroy (eliminar con manejo de DeleteRestrictionError)
  - Implementar modular_certification_params (strong parameters)
  - _Requirements: INT-011-2, INT-011-3, INT-011-4_

- [x] INT-011-BOLT-003: Crear vista new para formulario de creación
  - Crear archivo app/views/coordinator/modular_certifications/new.html.erb
  - Agregar content_for :title
  - Agregar breadcrumb navigation (Dashboard → Plan → Nuevo Módulo)
  - Agregar header card con título "Nuevo Módulo Formativo"
  - Renderizar form partial
  - Usar design system helpers para styling
  - _Requirements: INT-011-2_

- [x] INT-011-BOLT-004: Crear vista edit para formulario de edición
  - Crear archivo app/views/coordinator/modular_certifications/edit.html.erb
  - Agregar content_for :title
  - Agregar breadcrumb navigation (Dashboard → Plan → Editar Módulo)
  - Agregar header card con título "Editar Módulo Formativo"
  - Renderizar form partial
  - Usar design system helpers para styling
  - _Requirements: INT-011-3_

- [x] INT-011-BOLT-005: Crear partial de formulario compartido
  - Crear archivo app/views/coordinator/modular_certifications/_form.html.erb
  - Implementar form_with con model y URL dinámica
  - Agregar campo name (text_field, required)
  - Agregar campo position (number_field, required, min: 1)
  - Agregar campo duration_hours (number_field, optional, min: 0)
  - Agregar campo competencies (text_area, optional)
  - Mostrar errores de validación si existen
  - Agregar botones de submit y cancelar
  - Usar input_classes y button_classes del design system
  - _Requirements: INT-011-2, INT-011-3_

- [ ] INT-011-BOLT-006: Mejorar vista show de curriculum_plan con gestión de módulos
- [ ] 6.1 Agregar botón "Nuevo Módulo" en header de sección Estructura Curricular
  - Agregar link_to con new_coordinator_curriculum_plan_modular_certification_path
  - Usar button_classes(variant: :primary, size: :sm)
  - Incluir ícono de plus
  - _Requirements: INT-011-2_

- [ ] 6.2 Agregar acciones de editar y eliminar para cada módulo
  - Agregar link_to edit con ícono de editar
  - Agregar button_to destroy con ícono de eliminar
  - Agregar data-turbo-confirm para confirmación de eliminación
  - Usar estilos consistentes con design system
  - _Requirements: INT-011-3, INT-011-4_

- [ ] 6.3 Actualizar empty state con CTA accionable
  - Cambiar texto de placeholder a mensaje más claro
  - Agregar botón "Crear Primer Módulo" en empty state
  - Vincular a new_coordinator_curriculum_plan_modular_certification_path
  - _Requirements: INT-011-6_

- [ ] INT-011-BOLT-007: Escribir request specs para ModularCertificationsController
- [ ] 7.1 Crear archivo spec/requests/coordinator/modular_certifications_spec.rb
  - Configurar factories necesarias (user, academic_program, curriculum_plan, modular_certification)
  - Configurar let blocks para objetos de prueba
  - _Requirements: INT-011-1, INT-011-2, INT-011-3, INT-011-4, INT-011-5_

- [ ] 7.2 Escribir specs de autorización
  - Test: redirects when coordinator has no assigned program
  - Test: redirects when curriculum plan doesn't belong to coordinator's program
  - Test: allows access when coordinator owns the program
  - _Requirements: INT-011-5_

- [ ] 7.3 Escribir specs para GET #new
  - Test: renders new form successfully
  - Test: pre-fills next available position
  - _Requirements: INT-011-2_

- [ ] 7.4 Escribir specs para POST #create
  - Test: creates modular certification with valid params
  - Test: redirects to curriculum plan show
  - Test: displays success message
  - Test: re-renders form with invalid params
  - Test: displays error messages
  - _Requirements: INT-011-2_

- [ ] 7.5 Escribir specs para GET #edit
  - Test: renders edit form successfully
  - Test: pre-fills form with existing data
  - _Requirements: INT-011-3_

- [ ] 7.6 Escribir specs para PATCH #update
  - Test: updates modular certification with valid params
  - Test: redirects to curriculum plan show
  - Test: displays success message
  - Test: re-renders form with invalid params
  - Test: displays error messages
  - _Requirements: INT-011-3_

- [ ] 7.7 Escribir specs para DELETE #destroy
  - Test: deletes modular certification successfully
  - Test: redirects to curriculum plan show
  - Test: displays success message
  - Test: prevents deletion when has didactic units
  - Test: displays error message for restricted deletion
  - _Requirements: INT-011-4_
