# Requirements Document

## Introduction

Este documento especifica los requisitos para habilitar la gestión completa de módulos académicos (modular certifications) dentro del namespace de coordinador en Aurora16. La funcionalidad permitirá a los coordinadores académicos visualizar, crear, editar y eliminar módulos formativos asociados a los planes curriculares de su programa académico asignado, replicando la experiencia funcional existente en el namespace administrativo.

## Glossary

- **Aurora16**: Sistema de gestión curricular y planificación académica
- **Coordinator**: Usuario con rol de coordinador académico asignado a un programa específico
- **Modular Certification**: Módulo formativo certificable dentro de un plan curricular que agrupa unidades didácticas
- **Curriculum Plan**: Plan de estudios que define la estructura académica de un programa
- **Academic Program**: Programa académico (carrera técnica) al cual está asignado el coordinador
- **Coordinator Namespace**: Área de la aplicación accesible en /coordinator para usuarios con rol coordinador
- **Admin Namespace**: Área administrativa de la aplicación accesible en /admin para usuarios con rol admin
- **Didactic Unit**: Unidad didáctica (curso/asignatura) que pertenece a un módulo formativo
- **Position**: Número de orden que determina la secuencia de módulos en el plan curricular
- **Empty State**: Mensaje visual que se muestra cuando no existen registros en una lista
- **Confirmation Dialog**: Diálogo modal que solicita confirmación del usuario antes de ejecutar una acción destructiva

## Requirements

### Requirement INT-011-1

**User Story:** Como coordinador académico, quiero visualizar los módulos formativos de un plan curricular en la vista de detalle del plan dentro del namespace de coordinación, para conocer la estructura modular del plan de estudios sin acceder al área administrativa.

#### Acceptance Criteria

1. WHEN THE Coordinator accesses the curriculum plan detail view, THE Aurora16 SHALL display the modular certifications list in a dedicated section labeled "Estructura Curricular"
2. THE Aurora16 SHALL display modular certification position, name, duration hours, and competencies for each module in the list
3. THE Aurora16 SHALL order modular certifications by position in ascending order
4. THE Aurora16 SHALL display the count of didactic units associated with each modular certification
5. THE Aurora16 SHALL display an empty state message WHEN no modular certifications exist for the curriculum plan
6. THE Aurora16 SHALL restrict modular certifications display to only those belonging to the coordinator's assigned academic program curriculum plans

### Requirement INT-011-2

**User Story:** Como coordinador académico, quiero crear nuevos módulos formativos para un plan curricular desde el namespace de coordinación, para poder estructurar el plan de estudios sin depender del administrador.

#### Acceptance Criteria

1. THE Aurora16 SHALL provide a visible action button labeled "Nuevo Módulo" in the curriculum plan detail view to create a new modular certification
2. WHEN THE Coordinator clicks the create button, THE Aurora16 SHALL display a modular certification creation form within the coordinator namespace
3. THE Aurora16 SHALL require name and position fields in the creation form
4. THE Aurora16 SHALL allow optional duration hours and competencies fields in the creation form
5. THE Aurora16 SHALL automatically associate the new modular certification with the current curriculum plan
6. THE Aurora16 SHALL suggest the next available position number as default value in the position field
7. WHEN THE Coordinator submits a valid modular certification form, THE Aurora16 SHALL save the modular certification and redirect to the curriculum plan detail view
8. IF THE modular certification creation fails validation, THEN THE Aurora16 SHALL display error messages and preserve form data

### Requirement INT-011-3

**User Story:** Como coordinador académico, quiero editar los módulos formativos de un plan curricular desde el namespace de coordinación, para poder actualizar la información modular cuando sea necesario.

#### Acceptance Criteria

1. THE Aurora16 SHALL provide an edit action icon for each modular certification in the curriculum plan detail view
2. WHEN THE Coordinator clicks an edit icon, THE Aurora16 SHALL display the modular certification edit form within the coordinator namespace
3. THE Aurora16 SHALL pre-populate the edit form with current modular certification data
4. THE Aurora16 SHALL allow editing of name, position, duration hours, and competencies fields
5. THE Aurora16 SHALL validate that position is a positive integer and unique within the curriculum plan
6. WHEN THE Coordinator submits a valid edit form, THE Aurora16 SHALL update the modular certification and redirect to the curriculum plan detail view
7. IF THE modular certification update fails validation, THEN THE Aurora16 SHALL display error messages and preserve form data

### Requirement INT-011-4

**User Story:** Como coordinador académico, quiero eliminar módulos formativos de un plan curricular desde el namespace de coordinación, para poder reorganizar la estructura modular cuando sea necesario.

#### Acceptance Criteria

1. THE Aurora16 SHALL provide a delete action icon for each modular certification in the curriculum plan detail view
2. WHEN THE Coordinator clicks a delete icon, THE Aurora16 SHALL display a confirmation dialog requesting user confirmation
3. THE Aurora16 SHALL include a descriptive message in the confirmation dialog indicating the action consequences
4. WHEN THE Coordinator confirms deletion, THE Aurora16 SHALL delete the modular certification and redirect to the curriculum plan detail view with a success message
5. IF THE modular certification has associated didactic units, THEN THE Aurora16 SHALL prevent deletion and display an error message indicating the restriction
6. WHEN THE Coordinator cancels the confirmation dialog, THE Aurora16 SHALL close the dialog without performing any deletion

### Requirement INT-011-5

**User Story:** Como coordinador académico, quiero que todas las acciones de gestión de módulos formativos ocurran dentro del namespace de coordinación, para mantener una experiencia consistente sin salir de mi área de trabajo.

#### Acceptance Criteria

1. THE Aurora16 SHALL implement all modular certification routes under the /coordinator/curriculum_plans/:curriculum_plan_id namespace
2. THE Aurora16 SHALL use coordinator-specific controllers for all modular certification actions
3. THE Aurora16 SHALL maintain coordinator namespace URLs in all navigation links and redirects
4. THE Aurora16 SHALL validate coordinator ownership of the academic program before allowing any modular certification action
5. IF THE Coordinator attempts to access modular certifications for a non-assigned academic program curriculum plan, THEN THE Aurora16 SHALL deny access and redirect to coordinator dashboard

### Requirement INT-011-6

**User Story:** Como coordinador académico, quiero ver un mensaje claro cuando no existen módulos formativos en un plan curricular, para saber que puedo crear el primer módulo del plan.

#### Acceptance Criteria

1. WHEN no modular certifications exist for the curriculum plan, THE Aurora16 SHALL display an empty state placeholder in the "Estructura Curricular" section
2. THE Aurora16 SHALL include a descriptive message in the placeholder indicating no modular certifications exist
3. THE Aurora16 SHALL provide a call-to-action button in the placeholder to create the first modular certification
4. WHEN THE Coordinator clicks the placeholder call-to-action, THE Aurora16 SHALL navigate to the modular certification creation form


