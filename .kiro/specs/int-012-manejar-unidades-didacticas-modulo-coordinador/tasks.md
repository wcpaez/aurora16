# Implementation Plan

- [x] INT-012-BOLT-001: Configurar rutas anidadas para unidades didácticas en namespace coordinador
  - Agregar nested resources en config/routes.rb bajo namespace coordinator
  - Definir resources :modular_certifications con nested resources :didactic_units
  - Especificar only: [:new, :create, :edit, :update, :destroy] para didactic_units
  - Verificar que las rutas se generen correctamente con rake routes
  - _Requirements: INT-012-6_

- [ ] INT-012-BOLT-002: Crear controlador completo de unidades didácticas para coordinador
- [ ] 2.1 Crear archivo DidacticUnitsController con estructura completa
  - Crear app/controllers/coordinator/didactic_units_controller.rb
  - Heredar de Coordinator::BaseController
  - Implementar before_action filters (set_academic_program, validate_coordinator_ownership, set_modular_certification, validate_modular_certification_ownership, set_didactic_unit)
  - Implementar métodos privados de autorización
  - _Requirements: INT-012-6_

- [ ] 2.2 Implementar acciones CRUD completas
  - Implementar new (inicializar @didactic_unit con curriculum_plan_id)
  - Implementar create (guardar con validación, flash messages, redirect)
  - Implementar edit (@didactic_unit ya cargado)
  - Implementar update (actualizar con validación, flash messages, redirect)
  - Implementar destroy (eliminar con manejo de DeleteRestrictionError)
  - Implementar didactic_unit_params (strong parameters con indicators_attributes)
  - _Requirements: INT-012-2, INT-012-3, INT-012-4, INT-012-5_

- [ ] INT-012-BOLT-003: Crear vista new para formulario de creación
  - Crear archivo app/views/coordinator/didactic_units/new.html.erb
  - Agregar content_for :title
  - Agregar breadcrumb navigation (Dashboard → Plan → Módulo → Nueva Unidad)
  - Agregar header card con título "Nueva Unidad Didáctica"
  - Mostrar contexto del módulo formativo
  - Renderizar form partial
  - Usar design system helpers para styling
  - _Requirements: INT-012-2_

- [ ] INT-012-BOLT-004: Crear vista edit para formulario de edición
  - Crear archivo app/views/coordinator/didactic_units/edit.html.erb
  - Agregar content_for :title
  - Agregar breadcrumb navigation (Dashboard → Plan → Módulo → Editar Unidad)
  - Agregar header card con título "Editar Unidad Didáctica"
  - Mostrar contexto del módulo formativo
  - Renderizar form partial
  - Usar design system helpers para styling
  - _Requirements: INT-012-3_

- [ ] INT-012-BOLT-005: Crear partial de formulario compartido con todos los campos
- [ ] 5.1 Crear estructura básica del formulario
  - Crear archivo app/views/coordinator/didactic_units/_form.html.erb
  - Implementar form_with con model y URL dinámica
  - Agregar data-controller="totals" para cálculos automáticos
  - Mostrar errores de validación si existen
  - _Requirements: INT-012-2, INT-012-3_

- [ ] 5.2 Implementar campos básicos
  - Agregar campo name (text_field, required)
  - Agregar campo code (text_field, required)
  - Agregar campo recommended_semester (number_field, optional, min: 1)
  - Usar input_classes del design system
  - _Requirements: INT-012-2, INT-012-3_

- [ ] 5.3 Implementar sección de créditos con totales
  - Agregar grid con 3 columnas (teóricos, prácticos, total)
  - Agregar campo theoretical_credits (number_field, min: 0, data-action: "input->totals#calculate")
  - Agregar campo practical_credits (number_field, min: 0, data-action: "input->totals#calculate")
  - Agregar campo total credits (read-only, data-totals-target="totalCredits")
  - _Requirements: INT-012-2, INT-012-3, INT-012-8_

- [ ] 5.4 Implementar sección de horas con totales
  - Agregar grid con 3 columnas (teóricas, prácticas, total)
  - Agregar campo theoretical_hours (number_field, min: 0, data-action: "input->totals#calculate")
  - Agregar campo practical_hours (number_field, min: 0, data-action: "input->totals#calculate")
  - Agregar campo total hours (read-only, data-totals-target="totalHours")
  - _Requirements: INT-012-2, INT-012-3, INT-012-8_

- [ ] 5.5 Implementar campos de capacidad
  - Agregar campo capacity_type (select con opciones: technical, employability, required)
  - Agregar campo capacity_description (text_area, optional, rows: 4)
  - _Requirements: INT-012-2, INT-012-3_

- [ ] 5.6 Implementar sección de indicadores dinámicos
  - Agregar div con data-controller="nested-fields"
  - Agregar container para indicadores existentes
  - Renderizar indicadores existentes con campos description y contents
  - Agregar template para nuevos indicadores
  - Agregar botón "Agregar Indicador" con data-action="nested-fields#add"
  - Agregar botón "Eliminar" para cada indicador con data-action="nested-fields#remove"
  - Usar auto-resize controller para textareas
  - _Requirements: INT-012-2, INT-012-3, INT-012-5_

- [ ] 5.7 Implementar botones de acción
  - Agregar botón Cancelar (link_to curriculum_plan_path)
  - Agregar botón submit (context-aware: "Crear Unidad" vs "Actualizar")
  - Usar button_classes del design system
  - _Requirements: INT-012-2, INT-012-3_

- [ ] INT-012-BOLT-006: Mejorar vista show de curriculum_plan con gestión de unidades didácticas
- [ ] 6.1 Agregar botón "Agregar Unidad" para cada módulo
  - Agregar link_to con new_coordinator_modular_certification_didactic_unit_path
  - Usar button_classes(variant: :ghost, size: :sm)
  - Incluir ícono de plus
  - Posicionar junto a otros botones del módulo
  - _Requirements: INT-012-2_

- [ ] 6.2 Mostrar lista de unidades didácticas bajo cada módulo
  - Agregar sección anidada para didactic_units dentro de cada modular_certification
  - Mostrar name, code, credits, total_hours, indicator count
  - Usar card styling consistente con design system
  - _Requirements: INT-012-1_

- [ ] 6.3 Agregar acciones de editar y eliminar para cada unidad
  - Agregar link_to edit con ícono de editar
  - Agregar button_to destroy con ícono de eliminar
  - Agregar data-turbo-confirm para confirmación de eliminación
  - Usar estilos consistentes con design system
  - _Requirements: INT-012-3, INT-012-4_

- [ ] 6.4 Actualizar empty state para módulos sin unidades
  - Cambiar texto de placeholder a mensaje más claro
  - Agregar botón "Crear Primera Unidad" en empty state
  - Vincular a new_coordinator_modular_certification_didactic_unit_path
  - _Requirements: INT-012-7_

- [ ] INT-012-BOLT-007: Escribir request specs para DidacticUnitsController
- [ ] 7.1 Crear archivo spec/requests/coordinator/didactic_units_spec.rb
  - Configurar factories necesarias (user, academic_program, curriculum_plan, modular_certification, didactic_unit)
  - Configurar let blocks para objetos de prueba
  - Configurar coordinator con academic_program asignado
  - _Requirements: INT-012-1, INT-012-2, INT-012-3, INT-012-4, INT-012-5, INT-012-6_

- [ ] 7.2 Escribir specs de autorización
  - Test: redirects when coordinator has no assigned program
  - Test: redirects when modular certification doesn't belong to coordinator's program
  - Test: allows access when coordinator owns the program
  - _Requirements: INT-012-6_

- [ ] 7.3 Escribir specs para GET #new
  - Test: renders new form successfully
  - Test: pre-fills curriculum_plan_id from modular_certification
  - _Requirements: INT-012-2_

- [ ] 7.4 Escribir specs para POST #create
  - Test: creates didactic unit with valid params
  - Test: creates didactic unit with indicators
  - Test: redirects to curriculum plan show
  - Test: displays success message
  - Test: re-renders form with invalid params
  - Test: displays error messages
  - _Requirements: INT-012-2, INT-012-5_

- [ ] 7.5 Escribir specs para GET #edit
  - Test: renders edit form successfully
  - Test: pre-fills form with existing data including indicators
  - _Requirements: INT-012-3_

- [ ] 7.6 Escribir specs para PATCH #update
  - Test: updates didactic unit with valid params
  - Test: updates indicators correctly
  - Test: redirects to curriculum plan show
  - Test: displays success message
  - Test: re-renders form with invalid params
  - Test: displays error messages
  - _Requirements: INT-012-3, INT-012-5_

- [ ] 7.7 Escribir specs para DELETE #destroy
  - Test: deletes didactic unit successfully
  - Test: redirects to curriculum plan show
  - Test: displays success message
  - Test: prevents deletion when has course offerings
  - Test: displays error message for restricted deletion
  - _Requirements: INT-012-4_
