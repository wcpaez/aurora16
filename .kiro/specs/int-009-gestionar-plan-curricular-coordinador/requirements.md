# Requirements Document

## Introduction

Este documento especifica los requisitos para habilitar la gestión de planes curriculares (curriculum_plans) dentro del namespace de coordinador en Aurora16. La funcionalidad permitirá a los coordinadores académicos visualizar, crear y editar los planes de estudio asociados a su programa académico asignado, sin necesidad de acceder al namespace administrativo.

## Glossary

- **Aurora16**: Sistema de gestión curricular y planificación académica
- **Coordinator**: Usuario con rol de coordinador académico asignado a un programa específico
- **Curriculum Plan**: Plan de estudios que define la estructura académica de un programa (duración, créditos, vigencia)
- **Academic Program**: Programa académico (carrera técnica) al cual está asignado el coordinador
- **Coordinator Namespace**: Área de la aplicación accesible en /coordinator para usuarios con rol coordinador
- **Admin Namespace**: Área administrativa de la aplicación accesible en /admin para usuarios con rol admin
- **Placeholder**: Mensaje visual que se muestra cuando no existen registros en una lista

## Requirements

### Requirement INT-009-1

**User Story:** Como coordinador académico, quiero visualizar el listado de planes curriculares de mi programa en el dashboard de coordinación, para poder conocer los planes de estudio existentes sin acceder al área administrativa.

#### Acceptance Criteria

1. WHEN THE Coordinator accesses the coordinator dashboard, THE Aurora16 SHALL display the curriculum plans list below the academic program description
2. THE Aurora16 SHALL display curriculum plan name, duration years, total credits, active status, and validity dates for each plan in the list
3. THE Aurora16 SHALL order curriculum plans by active status first, then by name
4. THE Aurora16 SHALL display an empty state placeholder WHEN no curriculum plans exist for the academic program
5. THE Aurora16 SHALL restrict curriculum plans display to only those belonging to the coordinator's assigned academic program

### Requirement INT-009-2

**User Story:** Como coordinador académico, quiero crear nuevos planes curriculares para mi programa desde el namespace de coordinación, para poder gestionar la estructura académica sin depender del administrador.

#### Acceptance Criteria

1. THE Aurora16 SHALL provide a visible action button to create a new curriculum plan in the coordinator dashboard
2. WHEN THE Coordinator clicks the create button, THE Aurora16 SHALL display a curriculum plan creation form
3. THE Aurora16 SHALL require name, duration years, total credits, active from date, and active until date fields in the creation form
4. THE Aurora16 SHALL validate that active until date is after active from date
5. THE Aurora16 SHALL automatically associate the new curriculum plan with the coordinator's assigned academic program
6. WHEN THE Coordinator submits a valid curriculum plan form, THE Aurora16 SHALL save the curriculum plan and redirect to the curriculum plan detail view
7. IF THE curriculum plan creation fails validation, THEN THE Aurora16 SHALL display error messages and preserve form data

### Requirement INT-009-3

**User Story:** Como coordinador académico, quiero ver el detalle completo de un plan curricular desde el namespace de coordinación, para poder revisar toda la información del plan de estudios.

#### Acceptance Criteria

1. THE Aurora16 SHALL provide a clickable link for each curriculum plan in the list to access its detail view
2. WHEN THE Coordinator clicks a curriculum plan link, THE Aurora16 SHALL display the curriculum plan detail page within the coordinator namespace
3. THE Aurora16 SHALL display all curriculum plan attributes including name, duration, credits, validity dates, approval information, and status
4. THE Aurora16 SHALL display statistics showing total modular certifications and didactic units count
5. THE Aurora16 SHALL provide navigation back to the coordinator dashboard from the detail view

### Requirement INT-009-4

**User Story:** Como coordinador académico, quiero editar los planes curriculares de mi programa desde el namespace de coordinación, para poder actualizar la información académica cuando sea necesario.

#### Acceptance Criteria

1. THE Aurora16 SHALL provide an edit action link for each curriculum plan in the list
2. THE Aurora16 SHALL provide an edit button in the curriculum plan detail view
3. WHEN THE Coordinator clicks an edit link, THE Aurora16 SHALL display the curriculum plan edit form
4. THE Aurora16 SHALL pre-populate the edit form with current curriculum plan data
5. THE Aurora16 SHALL allow editing of name, duration years, total credits, active from date, active until date, active status, approved by, and approval date fields
6. THE Aurora16 SHALL validate that active until date is after active from date during update
7. WHEN THE Coordinator submits a valid edit form, THE Aurora16 SHALL update the curriculum plan and redirect to the detail view
8. IF THE curriculum plan update fails validation, THEN THE Aurora16 SHALL display error messages and preserve form data

### Requirement INT-009-5

**User Story:** Como coordinador académico, quiero que todas las acciones de gestión de planes curriculares ocurran dentro del namespace de coordinación, para mantener una experiencia consistente sin salir de mi área de trabajo.

#### Acceptance Criteria

1. THE Aurora16 SHALL implement all curriculum plan routes under the /coordinator namespace
2. THE Aurora16 SHALL use coordinator-specific controllers for all curriculum plan actions
3. THE Aurora16 SHALL maintain coordinator namespace URLs in all navigation links and redirects
4. THE Aurora16 SHALL validate coordinator ownership of the academic program before allowing any curriculum plan action
5. IF THE Coordinator attempts to access curriculum plans for a non-assigned academic program, THEN THE Aurora16 SHALL deny access and redirect to coordinator dashboard

### Requirement INT-009-6

**User Story:** Como coordinador académico, quiero ver un mensaje claro cuando no existen planes curriculares, para saber que puedo crear el primer plan de estudios.

#### Acceptance Criteria

1. WHEN no curriculum plans exist for the academic program, THE Aurora16 SHALL display an empty state placeholder
2. THE Aurora16 SHALL include a descriptive message in the placeholder indicating no curriculum plans exist
3. THE Aurora16 SHALL provide a call-to-action button in the placeholder to create the first curriculum plan
4. WHEN THE Coordinator clicks the placeholder call-to-action, THE Aurora16 SHALL navigate to the curriculum plan creation form
