# Requirements Document

## Introduction

Este documento especifica los requisitos para habilitar la gestión completa de unidades didácticas dentro de módulos formativos (modular certifications) en el namespace de coordinador en Aurora16. La funcionalidad permitirá a los coordinadores académicos visualizar, crear, editar y eliminar unidades didácticas asociadas a módulos formativos de los planes curriculares de su programa académico asignado, replicando la experiencia funcional existente en el namespace administrativo.

## Glossary

- **Aurora16**: Sistema de gestión curricular y planificación académica
- **Coordinator**: Usuario con rol de coordinador académico asignado a un programa específico
- **Didactic Unit**: Unidad didáctica (curso/asignatura) que pertenece a un módulo formativo
- **Modular Certification**: Módulo formativo certificable dentro de un plan curricular que agrupa unidades didácticas
- **Curriculum Plan**: Plan de estudios que define la estructura académica de un programa
- **Academic Program**: Programa académico (carrera técnica) al cual está asignado el coordinador
- **Coordinator Namespace**: Área de la aplicación accesible en /coordinator para usuarios con rol coordinador
- **Admin Namespace**: Área administrativa de la aplicación accesible en /admin para usuarios con rol admin
- **Capacity Type**: Tipo de capacidad de una unidad didáctica (técnica o empleabilidad)
- **Indicators**: Indicadores de logro asociados a una unidad didáctica (JSONB array)
- **Credits**: Créditos académicos desglosados en teóricos y prácticos
- **Hours**: Horas académicas desglosadas en teóricas y prácticas
- **Empty State**: Mensaje visual que se muestra cuando no existen registros en una lista
- **Confirmation Dialog**: Diálogo modal que solicita confirmación del usuario antes de ejecutar una acción destructiva

## Requirements

### Requirement INT-012-1

**User Story:** Como coordinador académico, quiero visualizar las unidades didácticas de cada módulo formativo en la vista de detalle del plan curricular dentro del namespace de coordinación, para conocer la estructura completa del plan de estudios sin acceder al área administrativa.

#### Acceptance Criteria

1. WHEN THE Coordinator accesses the curriculum plan detail view, THE Aurora16 SHALL display the didactic units list for each modular certification in a nested structure
2. THE Aurora16 SHALL display didactic unit name, code, credits, hours, and indicator count for each unit in the list
3. THE Aurora16 SHALL order didactic units by creation order within each modular certification
4. THE Aurora16 SHALL display an empty state message WHEN no didactic units exist for a modular certification
5. THE Aurora16 SHALL restrict didactic units display to only those belonging to the coordinator's assigned academic program curriculum plans

### Requirement INT-012-2

**User Story:** Como coordinador académico, quiero crear nuevas unidades didácticas para un módulo formativo desde el namespace de coordinación, para poder estructurar el contenido del módulo sin depender del administrador.

#### Acceptance Criteria

1. THE Aurora16 SHALL provide a visible action button labeled "Agregar Unidad" for each modular certification in the curriculum plan detail view to create a new didactic unit
2. WHEN THE Coordinator clicks the create button, THE Aurora16 SHALL display a didactic unit creation form within the coordinator namespace
3. THE Aurora16 SHALL require name, code, and capacity_type fields in the creation form
4. THE Aurora16 SHALL allow optional theoretical_credits, practical_credits, theoretical_hours, practical_hours, recommended_semester, capacity_description, and indicators fields in the creation form
5. THE Aurora16 SHALL automatically associate the new didactic unit with the current modular certification and curriculum plan
6. THE Aurora16 SHALL calculate and display total credits and total hours dynamically as the user enters values
7. WHEN THE Coordinator submits a valid didactic unit form, THE Aurora16 SHALL save the didactic unit and redirect to the curriculum plan detail view
8. IF THE didactic unit creation fails validation, THEN THE Aurora16 SHALL display error messages and preserve form data

### Requirement INT-012-3

**User Story:** Como coordinador académico, quiero editar las unidades didácticas de un módulo formativo desde el namespace de coordinación, para poder actualizar la información de las unidades cuando sea necesario.

#### Acceptance Criteria

1. THE Aurora16 SHALL provide an edit action icon for each didactic unit in the curriculum plan detail view
2. WHEN THE Coordinator clicks an edit icon, THE Aurora16 SHALL display the didactic unit edit form within the coordinator namespace
3. THE Aurora16 SHALL pre-populate the edit form with current didactic unit data including all indicators
4. THE Aurora16 SHALL allow editing of name, code, capacity_type, capacity_description, credits, hours, recommended_semester, and indicators fields
5. THE Aurora16 SHALL validate that code is unique within the curriculum plan
6. WHEN THE Coordinator submits a valid edit form, THE Aurora16 SHALL update the didactic unit and redirect to the curriculum plan detail view
7. IF THE didactic unit update fails validation, THEN THE Aurora16 SHALL display error messages and preserve form data

### Requirement INT-012-4

**User Story:** Como coordinador académico, quiero eliminar unidades didácticas de un módulo formativo desde el namespace de coordinación, para poder reorganizar la estructura del módulo cuando sea necesario.

#### Acceptance Criteria

1. THE Aurora16 SHALL provide a delete action icon for each didactic unit in the curriculum plan detail view
2. WHEN THE Coordinator clicks a delete icon, THE Aurora16 SHALL display a confirmation dialog requesting user confirmation
3. THE Aurora16 SHALL include a descriptive message in the confirmation dialog indicating the action consequences
4. WHEN THE Coordinator confirms deletion, THE Aurora16 SHALL delete the didactic unit and redirect to the curriculum plan detail view with a success message
5. IF THE didactic unit has associated course offerings, THEN THE Aurora16 SHALL prevent deletion and display an error message indicating the restriction
6. WHEN THE Coordinator cancels the confirmation dialog, THE Aurora16 SHALL close the dialog without performing any deletion

### Requirement INT-012-5

**User Story:** Como coordinador académico, quiero gestionar indicadores de logro dinámicamente en el formulario de unidades didácticas, para poder definir múltiples indicadores con descripción y contenidos asociados.

#### Acceptance Criteria

1. THE Aurora16 SHALL provide an "Agregar Indicador" button in the didactic unit form to add new indicator fields dynamically
2. WHEN THE Coordinator clicks the add indicator button, THE Aurora16 SHALL add a new indicator field group with description and contents inputs
3. THE Aurora16 SHALL provide a remove button for each indicator field group to delete it from the form
4. THE Aurora16 SHALL display indicator numbers sequentially starting from 1
5. THE Aurora16 SHALL preserve all indicator data when form validation fails
6. THE Aurora16 SHALL save all indicators as a JSONB array in the didactic_unit record

### Requirement INT-012-6

**User Story:** Como coordinador académico, quiero que todas las acciones de gestión de unidades didácticas ocurran dentro del namespace de coordinación, para mantener una experiencia consistente sin salir de mi área de trabajo.

#### Acceptance Criteria

1. THE Aurora16 SHALL implement all didactic unit routes under the /coordinator/modular_certifications/:modular_certification_id namespace
2. THE Aurora16 SHALL use coordinator-specific controllers for all didactic unit actions
3. THE Aurora16 SHALL maintain coordinator namespace URLs in all navigation links and redirects
4. THE Aurora16 SHALL validate coordinator ownership of the academic program before allowing any didactic unit action
5. IF THE Coordinator attempts to access didactic units for a non-assigned academic program curriculum plan, THEN THE Aurora16 SHALL deny access and redirect to coordinator dashboard

### Requirement INT-012-7

**User Story:** Como coordinador académico, quiero ver un mensaje claro cuando no existen unidades didácticas en un módulo formativo, para saber que puedo crear la primera unidad del módulo.

#### Acceptance Criteria

1. WHEN no didactic units exist for a modular certification, THE Aurora16 SHALL display an empty state placeholder in the module's unit list
2. THE Aurora16 SHALL include a descriptive message in the placeholder indicating no didactic units exist
3. THE Aurora16 SHALL provide a call-to-action button in the placeholder to create the first didactic unit
4. WHEN THE Coordinator clicks the placeholder call-to-action, THE Aurora16 SHALL navigate to the didactic unit creation form

### Requirement INT-012-8

**User Story:** Como coordinador académico, quiero que el formulario de unidades didácticas calcule automáticamente los totales de créditos y horas, para evitar errores de cálculo manual y mejorar la eficiencia.

#### Acceptance Criteria

1. THE Aurora16 SHALL display a read-only total credits field that sums theoretical_credits and practical_credits
2. THE Aurora16 SHALL display a read-only total hours field that sums theoretical_hours and practical_hours
3. WHEN THE Coordinator enters or modifies credit values, THE Aurora16 SHALL update the total credits field immediately
4. WHEN THE Coordinator enters or modifies hour values, THE Aurora16 SHALL update the total hours field immediately
5. THE Aurora16 SHALL use JavaScript Stimulus controller to perform real-time calculations without page reload
