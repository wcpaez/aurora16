# Implementation Plan

- [x] INT-008-BOLT-001: Configurar routes para edición de programa académico en namespace coordinator
  - Agregar singular resource :academic_program con only: [:edit, :update] en namespace coordinator
  - Verificar que las rutas se generan correctamente con rake routes
  - _Requirements: INT-008-1_

- [x] INT-008-BOLT-002: Crear controller Coordinator::AcademicProgramsController
  - Crear archivo app/controllers/coordinator/academic_programs_controller.rb
  - Heredar de Coordinator::BaseController
  - Implementar before_action :set_academic_program
  - Implementar before_action :validate_coordinator_ownership
  - _Requirements: INT-008-1, INT-008-8_

- [x] INT-008-BOLT-003: Implementar action edit en controller
  - Implementar método edit que renderiza la vista de edición
  - El método debe ser simple ya que @academic_program se setea en before_action
  - _Requirements: INT-008-1_

- [x] INT-008-BOLT-004: Implementar action update en controller
  - Implementar método update que procesa el formulario
  - Manejar caso de éxito: flash success y redirect
  - Manejar caso de error: flash error y re-render edit
  - _Requirements: INT-008-7_

- [x] INT-008-BOLT-005: Implementar métodos privados del controller
- [ ] 5.1 Implementar set_academic_program
  - Obtener current_user.coordinated_program
  - Asignar a @academic_program
  - Redirect a coordinator_root_path con alert si no existe programa
  - _Requirements: INT-008-1_

- [ ] 5.2 Implementar validate_coordinator_ownership
  - Validar que @academic_program pertenece a current_user
  - Agregar validación adicional si es necesario
  - _Requirements: INT-008-1_

- [ ] 5.3 Implementar academic_program_params
  - Permitir solo campos editables por coordinador
  - Incluir: name, code, description, graduation_profile
  - Incluir: specific_competencies (array), performance_scopes (array)
  - Incluir: employability_competencies (array de hashes con title y description)
  - NO incluir: organization_id, coordinator_id, active
  - Limpiar valores vacíos de arrays (igual que en admin)
  - _Requirements: INT-008-3, INT-008-7, INT-008-8_

- [x] INT-008-BOLT-006: Crear vista edit.html.erb
  - Crear archivo app/views/coordinator/academic_programs/edit.html.erb
  - Agregar content_for :title y :page_title
  - Crear breadcrumb simplificado (Dashboard → Editar Programa)
  - Crear container con max-w-3xl
  - Agregar card con bg-white, rounded-xl, border, shadow-sm
  - Agregar título y descripción
  - Renderizar partial form
  - _Requirements: INT-008-2_

- [x] INT-008-BOLT-007: Crear formulario _form.html.erb
  - Crear archivo app/views/coordinator/academic_programs/_form.html.erb
  - Configurar form_with con model, url coordinator_academic_program_path, method: :patch
  - Agregar clase space-y-6 al formulario
  - _Requirements: INT-008-2, INT-008-8_

- [ ] INT-008-BOLT-008: Implementar sección de errores en formulario
  - Agregar bloque condicional para mostrar errores de validación
  - Usar estilos del design system (border-red-200, bg-red-50)
  - Mostrar lista de errores con full_messages
  - _Requirements: INT-008-7_

- [ ] INT-008-BOLT-009: Implementar campos básicos del formulario
- [ ] 9.1 Implementar campo name
  - Agregar label "Nombre del Programa"
  - Agregar text_field con input_classes helper
  - Marcar como required
  - Agregar placeholder apropiado
  - _Requirements: INT-008-2_

- [ ] 9.2 Implementar campo code
  - Agregar label "Código del Programa"
  - Agregar text_field con input_classes helper
  - Marcar como required
  - Agregar placeholder y texto de ayuda
  - _Requirements: INT-008-2_

- [ ] 9.3 Implementar campo description
  - Agregar label "Descripción"
  - Agregar text_area con 4 rows
  - Usar input_classes helper
  - Agregar placeholder apropiado
  - _Requirements: INT-008-2_

- [ ] 9.4 Implementar campo graduation_profile
  - Agregar label "Perfil de Egreso"
  - Agregar text_area con 5 rows
  - Usar input_classes helper
  - Agregar placeholder apropiado
  - _Requirements: INT-008-2_

- [ ] INT-008-BOLT-010: Implementar sección de Competencias Específicas
  - Agregar div con data-controller="array-field"
  - Agregar label "Competencias Específicas (Unidades de Competencia)"
  - Crear container con data-array-field-target="container"
  - Iterar sobre specific_competencies (o [""] si está vacío)
  - Crear items con input y botón remove
  - Agregar botón "+ Agregar competencia" con data-action="array-field#add"
  - Agregar template con estructura de item
  - _Requirements: INT-008-4_

- [ ] INT-008-BOLT-011: Implementar sección de Competencias para la Empleabilidad
  - Agregar div con data-controller="employability-field"
  - Agregar label "Competencias para la Empleabilidad"
  - Crear container con data-employability-field-target="container"
  - Iterar sobre employability_competencies (o [{"title" => "", "description" => ""}] si está vacío)
  - Crear bloques con border, rounded-lg, padding
  - Cada bloque con input para title y textarea para description
  - Agregar botón remove en cada bloque
  - Agregar botón "+ Agregar competencia de empleabilidad" con data-action="employability-field#add"
  - Agregar template con estructura de bloque
  - _Requirements: INT-008-5_

- [ ] INT-008-BOLT-012: Implementar sección de Ámbitos de Desempeño
  - Agregar div con data-controller="array-field"
  - Agregar label "Ámbitos de Desempeño"
  - Crear container con data-array-field-target="container"
  - Iterar sobre performance_scopes (o [""] si está vacío)
  - Crear items con input y botón remove
  - Agregar botón "+ Agregar ámbito" con data-action="array-field#add"
  - Agregar template con estructura de item
  - _Requirements: INT-008-6_

- [ ] INT-008-BOLT-013: Implementar botones de acción del formulario
  - Crear div con flex, justify-end, gap-3, border-t
  - Agregar link "Cancelar" a coordinator_root_path con button_classes(variant: :ghost)
  - Agregar submit "Actualizar" con button_classes(variant: :primary)
  - _Requirements: INT-008-7_

- [ ] INT-008-BOLT-014: Agregar link de edición en dashboard de coordinador
  - Abrir app/views/coordinator/dashboard/index.html.erb
  - Agregar botón o link "Editar Programa" en el card de programa académico
  - Usar edit_coordinator_academic_program_path como URL
  - Aplicar estilos del design system
  - _Requirements: INT-008-1_

- [ ] INT-008-BOLT-015: Crear request specs para controller
- [ ] 15.1 Crear archivo spec/requests/coordinator/academic_programs_spec.rb
  - Configurar describe block para Coordinator::AcademicProgramsController
  - Configurar let blocks para user, organization, academic_program
  - Configurar before block para sign_in user
  - _Requirements: INT-008-8_

- [ ] 15.2 Escribir specs para GET edit
  - Test: coordinador con programa asignado renderiza formulario
  - Test: coordinador sin programa asignado redirect con error
  - Test: verifica que campos restringidos no están en la vista
  - _Requirements: INT-008-1, INT-008-3_

- [ ] 15.3 Escribir specs para PATCH update
  - Test: con datos válidos actualiza y redirect con éxito
  - Test: con datos inválidos re-render con errores
  - Test: intento de actualizar organization_id es ignorado
  - Test: intento de actualizar coordinator_id es ignorado
  - Test: intento de actualizar active es ignorado
  - Test: coordinador sin programa redirect con error
  - _Requirements: INT-008-7, INT-008-3_

- [ ] INT-008-BOLT-016: Ejecutar manual testing checklist
  - Acceder a edit como coordinador con programa asignado
  - Verificar que campos restringidos no se muestran
  - Agregar/eliminar competencias específicas
  - Agregar/eliminar competencias de empleabilidad
  - Agregar/eliminar ámbitos de desempeño
  - Guardar con datos válidos
  - Guardar con datos inválidos
  - Verificar que organization_id, coordinator_id, active no se actualizan
  - Acceder como coordinador sin programa asignado
  - Comparar UI con admin edit view
  - _Requirements: INT-008-1, INT-008-2, INT-008-3, INT-008-4, INT-008-5, INT-008-6, INT-008-7_
