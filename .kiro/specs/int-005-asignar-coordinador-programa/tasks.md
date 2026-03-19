# Implementation Plan

## Overview

Este plan de implementación desglosa la funcionalidad de asignación de coordinadores a programas académicos en tareas incrementales y accionables. Cada tarea construye sobre las anteriores, comenzando con la base de datos y modelos, luego el controlador, las vistas, y finalmente las pruebas.

---

## Tasks

- [x] INT-005-BOLT-001: Crear migración para agregar coordinator_id a academic_programs
  - Generar migración con `rails g migration AddCoordinatorToAcademicPrograms`
  - Agregar columna `coordinator_id` como referencia a users (nullable)
  - Agregar foreign key constraint con on_delete: :nullify
  - Crear índice único parcial: `add_index :academic_programs, :coordinator_id, unique: true, where: "coordinator_id IS NOT NULL"`
  - Ejecutar migración con `rails db:migrate`
  - _Requirements: INT-005-1_

- [x] INT-005-BOLT-002: Actualizar modelo AcademicProgram con asociación y validaciones
- [ ] 2.1 Agregar asociación belongs_to :coordinator
  - Definir `belongs_to :coordinator, class_name: "User", optional: true`
  - _Requirements: INT-005-1_

- [ ] 2.2 Implementar validación de unicidad con mensaje contextual
  - Agregar validación de uniqueness para coordinator_id con mensaje dinámico que incluye nombre del programa conflictivo
  - Usar lambda para generar mensaje personalizado
  - Permitir nil con `allow_nil: true`
  - _Requirements: INT-005-2_

- [ ] 2.3 Implementar validación de rol de coordinador
  - Crear método privado `coordinator_must_have_coordinator_role`
  - Validar que el usuario tenga rol coordinator cuando coordinator_id está presente
  - Agregar validate callback con condición `if: :coordinator_id?`
  - _Requirements: INT-005-2_

- [ ] 2.4 Agregar scopes para filtrar programas
  - Implementar scope `with_coordinator` para programas con coordinador asignado
  - Implementar scope `without_coordinator` para programas sin coordinador
  - _Requirements: INT-005-1_

- [ ] 2.5 Agregar métodos helper para acceso a datos del coordinador
  - Implementar `has_coordinator?` que retorna true si coordinator_id está presente
  - Implementar `coordinator_name` que retorna full_name o display_name del coordinador
  - Implementar `coordinator_email` que retorna email del coordinador
  - _Requirements: INT-005-1_

- [x] INT-005-BOLT-003: Actualizar modelo User con asociación inversa
- [ ] 3.1 Agregar asociación has_one :coordinated_program
  - Definir `has_one :coordinated_program, class_name: "AcademicProgram", foreign_key: :coordinator_id, dependent: :nullify`
  - _Requirements: INT-005-6_

- [ ] 3.2 Agregar scopes para filtrar coordinadores
  - Implementar scope `coordinators_with_program` usando joins
  - Implementar scope `coordinators_without_program` usando left_joins y where
  - _Requirements: INT-005-6_

- [ ] 3.3 Agregar métodos helper para programa coordinado
  - Implementar `has_coordinated_program?` que retorna true si coordinated_program está presente
  - Implementar `coordinated_program_name` que retorna nombre del programa coordinado
  - _Requirements: INT-005-6_

- [x] INT-005-BOLT-004: Actualizar controlador AcademicProgramsController
- [ ] 4.1 Agregar eager loading de coordinator
  - Modificar `set_academic_program` para incluir `.includes(:coordinator)`
  - Modificar `index` action para incluir `academic_programs: :coordinator` en includes
  - _Requirements: INT-005-4, INT-005-5_

- [ ] 4.2 Agregar before_action para cargar coordinadores
  - Crear método privado `load_coordinators`
  - Cargar usuarios con rol coordinator ordenados alfabéticamente
  - Usar `order(Arel.sql("COALESCE(NULLIF(first_name, ''), email) ASC"))`
  - Agregar before_action para new, edit, create, update
  - _Requirements: INT-005-3_

- [ ] 4.3 Incluir coordinator_id en strong parameters
  - Agregar `:coordinator_id` a la lista de parámetros permitidos en `academic_program_params`
  - _Requirements: INT-005-3_

- [x] INT-005-BOLT-005: Actualizar vista de formulario (_form.html.erb)
- [ ] 5.1 Agregar campo select para coordinador
  - Insertar campo después del campo de organización
  - Usar `f.select :coordinator_id` con options_from_collection_for_select
  - Formato de opción: "Nombre (email)"
  - Incluir opción blank "Sin coordinador asignado"
  - Aplicar input_classes del design system con estado error si hay errores
  - _Requirements: INT-005-3_

- [ ] 5.2 Agregar manejo de errores de validación
  - Mostrar mensaje de error debajo del select si `academic_program.errors[:coordinator_id].any?`
  - Usar clase `text-red-600` para el mensaje de error
  - _Requirements: INT-005-7_

- [ ] 5.3 Agregar hint text explicativo
  - Agregar párrafo con clase `text-slate-500` explicando restricción de unicidad
  - Texto: "Un coordinador solo puede estar asignado a un programa a la vez"
  - _Requirements: INT-005-3_

- [x] INT-005-BOLT-006: Actualizar vista de detalle (show.html.erb)
- [ ] 6.1 Agregar card de coordinador académico
  - Crear nueva card después de "Info Card" con título "Coordinador Académico"
  - Usar clases del design system: `bg-white rounded-xl border border-slate-200 p-6 shadow-sm`
  - _Requirements: INT-005-4_

- [ ] 6.2 Implementar estado con coordinador asignado
  - Mostrar nombre del coordinador con `coordinator_name`
  - Mostrar email del coordinador como link mailto
  - Agregar link "Cambiar coordinador" que lleva a edit
  - _Requirements: INT-005-4_

- [ ] 6.3 Implementar estado sin coordinador
  - Mostrar ícono de usuario (SVG) centrado
  - Mostrar mensaje "No hay coordinador asignado"
  - Agregar link "Asignar coordinador" que lleva a edit
  - _Requirements: INT-005-4_

- [x] INT-005-BOLT-007: Actualizar vista de índice (index.html.erb)
- [ ] 7.1 Modificar layout de programas a grid de 3 columnas
  - Cambiar estructura de programa a `grid grid-cols-1 md:grid-cols-3 gap-4`
  - Columna 1: Nombre y código del programa
  - Columna 2: Coordinador
  - Columna 3: Planes de estudio
  - _Requirements: INT-005-5_

- [ ] 7.2 Agregar columna de coordinador
  - Mostrar label "Coordinador" con clase `text-slate-500`
  - Mostrar `coordinator_name` si existe, o "—" si no hay coordinador
  - Usar clase `text-slate-900` para el nombre
  - _Requirements: INT-005-5_

- [x] INT-005-BOLT-008: Escribir tests de modelo para AcademicProgram
- [ ] 8.1 Escribir tests de asociaciones
  - Test: should belong_to(:coordinator).class_name("User").optional
  - _Requirements: INT-005-1_

- [ ] 8.2 Escribir tests de validación de unicidad
  - Test: previene asignar mismo coordinador a múltiples programas
  - Test: permite actualizar programa con mismo coordinador
  - Test: permite nil coordinator
  - Test: mensaje de error incluye nombre del programa conflictivo
  - _Requirements: INT-005-2_

- [ ] 8.3 Escribir tests de validación de rol
  - Test: rechaza usuarios sin rol coordinator
  - Test: mensaje de error indica que debe ser coordinador
  - _Requirements: INT-005-2_

- [ ] 8.4 Escribir tests de scopes
  - Test: with_coordinator filtra programas con coordinador
  - Test: without_coordinator filtra programas sin coordinador
  - _Requirements: INT-005-1_

- [ ] 8.5 Escribir tests de métodos helper
  - Test: has_coordinator? retorna true cuando hay coordinador
  - Test: has_coordinator? retorna false cuando no hay coordinador
  - Test: coordinator_name retorna nombre del coordinador
  - Test: coordinator_email retorna email del coordinador
  - _Requirements: INT-005-1_

- [x] INT-005-BOLT-009: Escribir tests de modelo para User
- [ ] 9.1 Escribir tests de asociación inversa
  - Test: should have_one(:coordinated_program).class_name("AcademicProgram")
  - _Requirements: INT-005-6_

- [ ] 9.2 Escribir tests de scopes de coordinadores
  - Test: coordinators_with_program filtra coordinadores con programa
  - Test: coordinators_without_program filtra coordinadores sin programa
  - _Requirements: INT-005-6_

- [ ] 9.3 Escribir tests de métodos helper
  - Test: has_coordinated_program? retorna true cuando hay programa
  - Test: coordinated_program_name retorna nombre del programa
  - _Requirements: INT-005-6_

- [ ] INT-005-BOLT-010: Escribir tests de controlador
- [ ] 10.1 Escribir test de show con coordinador
  - Test: GET show muestra información del coordinador cuando está asignado
  - Verificar que response incluye nombre y email del coordinador
  - _Requirements: INT-005-4_

- [ ] 10.2 Escribir test de show sin coordinador
  - Test: GET show muestra mensaje "No hay coordinador asignado" cuando no está asignado
  - _Requirements: INT-005-4_

- [ ] 10.3 Escribir test de asignación exitosa
  - Test: PATCH update asigna coordinador exitosamente
  - Verificar que programa.reload.coordinator es el coordinador asignado
  - Verificar flash[:success]
  - _Requirements: INT-005-3, INT-005-7_

- [ ] 10.4 Escribir test de remoción de coordinador
  - Test: PATCH update con coordinator_id blank remueve coordinador
  - Verificar que programa.reload.coordinator es nil
  - _Requirements: INT-005-3_

- [ ] 10.5 Escribir test de validación de duplicado
  - Test: PATCH update rechaza coordinador ya asignado a otro programa
  - Verificar response status :unprocessable_entity
  - Verificar que response.body incluye "ya está asignado"
  - _Requirements: INT-005-2, INT-005-7_

- [ ] INT-005-BOLT-011: Actualizar factory de academic_program
- [ ] 11.1 Agregar trait para programa con coordinador
  - Crear trait `with_coordinator` que asocia un usuario con rol coordinator
  - Usar `association :coordinator, factory: :user, role: :coordinator`
  - _Requirements: INT-005-1_

---

## Notes

- Todas las tareas son obligatorias para una implementación completa y robusta
- Cada tarea referencia los requirements específicos que implementa
- Las tareas están ordenadas para construir incrementalmente la funcionalidad
- Se recomienda ejecutar `rails db:migrate` después de BOLT-001
- Se recomienda ejecutar tests después de cada fase de implementación para validar el progreso
