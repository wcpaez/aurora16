# Implementation Plan

- [x] INT-009-BOLT-001: Configurar rutas para curriculum_plans en namespace coordinator
  - Agregar `resources :curriculum_plans, except: [:index, :destroy]` en namespace coordinator
  - Verificar que las rutas generadas sean correctas con `bin/rails routes | grep coordinator`
  - _Requirements: INT-009-5_

- [x] INT-009-BOLT-002: Crear Coordinator::CurriculumPlansController con validaciones de ownership
- [ ] 2.1 Crear archivo del controller con estructura base
  - Crear `app/controllers/coordinator/curriculum_plans_controller.rb`
  - Heredar de `Coordinator::BaseController`
  - Definir before_actions: `set_academic_program`, `validate_coordinator_ownership`, `set_curriculum_plan`, `validate_curriculum_plan_ownership`
  - _Requirements: INT-009-5_

- [ ] 2.2 Implementar métodos privados de validación
  - Implementar `set_academic_program` (obtener programa del coordinador)
  - Implementar `validate_coordinator_ownership` (validar que el programa pertenece al coordinador)
  - Implementar `set_curriculum_plan` (cargar curriculum_plan con includes)
  - Implementar `validate_curriculum_plan_ownership` (validar que el plan pertenece al programa)
  - Implementar `curriculum_plan_params` (strong parameters)
  - _Requirements: INT-009-5_

- [ ] INT-009-BOLT-003: Implementar acción show para visualizar detalle de curriculum_plan
  - Implementar método `show` en el controller
  - Cargar modular_certifications con includes de didactic_units
  - Calcular estadísticas: total_modules, total_units
  - _Requirements: INT-009-3_

- [ ] INT-009-BOLT-004: Implementar acciones new y create para crear curriculum_plans
- [ ] 4.1 Implementar acción new
  - Crear método `new` que inicializa @curriculum_plan
  - Pre-asignar academic_program_id del coordinador
  - _Requirements: INT-009-2_

- [ ] 4.2 Implementar acción create
  - Crear método `create` que instancia curriculum_plan con params
  - Validar y guardar curriculum_plan
  - Redirigir a show en éxito, render new en error
  - Configurar mensajes flash apropiados
  - _Requirements: INT-009-2_

- [ ] INT-009-BOLT-005: Implementar acciones edit y update para editar curriculum_plans
- [ ] 5.1 Implementar acción edit
  - Crear método `edit` (usa @curriculum_plan de before_action)
  - _Requirements: INT-009-4_

- [ ] 5.2 Implementar acción update
  - Crear método `update` que actualiza curriculum_plan con params
  - Redirigir a show en éxito, render edit en error
  - Configurar mensajes flash apropiados
  - _Requirements: INT-009-4_

- [ ] INT-009-BOLT-006: Crear vista show para detalle de curriculum_plan
  - Crear `app/views/coordinator/curriculum_plans/show.html.erb`
  - Implementar breadcrumb (Dashboard → Nombre del plan)
  - Implementar header con nombre, badge de estado, y botón editar
  - Implementar card de información con datos del plan
  - Implementar card de estadísticas (módulos y unidades)
  - Implementar card de aprobación (si existe approved_by)
  - Implementar sección placeholder para módulos (futura implementación)
  - _Requirements: INT-009-3_

- [ ] INT-009-BOLT-007: Crear vistas new y edit con formulario compartido
- [ ] 7.1 Crear partial del formulario
  - Crear `app/views/coordinator/curriculum_plans/_form.html.erb`
  - Implementar campos: name, duration_years, total_credits, active_from, active_until, active, approved_by, approval_date
  - Usar design system helpers para inputs y botones
  - Implementar validaciones de cliente (fecha fin > fecha inicio)
  - Mostrar errores de validación
  - _Requirements: INT-009-2, INT-009-4_

- [ ] 7.2 Crear vista new
  - Crear `app/views/coordinator/curriculum_plans/new.html.erb`
  - Implementar breadcrumb (Dashboard → Nuevo Plan)
  - Implementar header con título
  - Renderizar partial _form
  - _Requirements: INT-009-2_

- [ ] 7.3 Crear vista edit
  - Crear `app/views/coordinator/curriculum_plans/edit.html.erb`
  - Implementar breadcrumb (Dashboard → Nombre del plan → Editar)
  - Implementar header con título
  - Renderizar partial _form
  - _Requirements: INT-009-4_

- [ ] INT-009-BOLT-008: Modificar dashboard para incluir listado de curriculum_plans
- [ ] 8.1 Actualizar Coordinator::DashboardController
  - Modificar método `index` para cargar @curriculum_plans
  - Ordenar por active desc, name asc
  - _Requirements: INT-009-1_

- [ ] 8.2 Crear partial para card de curriculum_plan
  - Crear `app/views/coordinator/curriculum_plans/_curriculum_plan_card.html.erb`
  - Mostrar nombre, badge de estado, duración, créditos, fechas de vigencia
  - Incluir link a show (flecha de navegación)
  - _Requirements: INT-009-1_

- [ ] 8.3 Integrar listado en dashboard
  - Modificar `app/views/coordinator/dashboard/index.html.erb`
  - Agregar sección "Planes de Estudio" debajo de la descripción del programa
  - Incluir botón "Nuevo Plan" en el header de la sección
  - Iterar sobre @curriculum_plans y renderizar partial _curriculum_plan_card
  - Implementar empty state con placeholder y call-to-action
  - _Requirements: INT-009-1, INT-009-6_

- [ ] INT-009-BOLT-009: Crear request specs para curriculum_plans en coordinator
- [ ] 9.1 Crear archivo de specs
  - Crear `spec/requests/coordinator/curriculum_plans_spec.rb`
  - Configurar factories y helpers necesarios
  - _Requirements: INT-009-1, INT-009-2, INT-009-3, INT-009-4, INT-009-5_

- [ ] 9.2 Escribir specs para acción show
  - Spec: coordinador puede ver curriculum_plan de su programa
  - Spec: coordinador NO puede ver curriculum_plan de otro programa
  - Spec: usuario sin programa es redirigido
  - _Requirements: INT-009-3, INT-009-5_

- [ ] 9.3 Escribir specs para acciones new y create
  - Spec: coordinador puede acceder a formulario new
  - Spec: coordinador puede crear curriculum_plan válido
  - Spec: creación falla con datos inválidos
  - Spec: curriculum_plan se asocia automáticamente al programa del coordinador
  - _Requirements: INT-009-2, INT-009-5_

- [ ] 9.4 Escribir specs para acciones edit y update
  - Spec: coordinador puede acceder a formulario edit
  - Spec: coordinador puede actualizar curriculum_plan válido
  - Spec: actualización falla con datos inválidos
  - Spec: coordinador NO puede editar curriculum_plan de otro programa
  - _Requirements: INT-009-4, INT-009-5_
