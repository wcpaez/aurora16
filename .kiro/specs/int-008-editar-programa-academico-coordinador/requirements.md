# Requirements Document

## Introduction

Este documento define los requisitos para habilitar la edición de programas académicos en el namespace coordinador de Aurora16. La funcionalidad permitirá a los coordinadores editar la información del programa académico que coordinan, manteniendo la misma UI y comportamiento funcional que la pantalla de admin, pero ocultando campos específicos que no corresponden al rol de coordinador.

## Glossary

- **Aurora16**: Sistema de gestión curricular y planificación académica
- **Coordinator**: Usuario con rol de coordinador en el sistema
- **Academic Program**: Programa académico (carrera técnica) gestionado por una institución
- **Admin Edit View**: Vista de edición de programa académico en el namespace admin
- **Coordinator Edit View**: Vista de edición de programa académico en el namespace coordinador
- **Specific Competencies**: Competencias específicas (unidades de competencia) del programa académico
- **Employability Competencies**: Competencias para la empleabilidad del programa académico
- **Performance Scopes**: Ámbitos de desempeño del programa académico
- **Array Field Controller**: Stimulus controller para gestionar campos dinámicos de arrays
- **Employability Field Controller**: Stimulus controller para gestionar competencias de empleabilidad

## Requirements

### Requirement INT-008-1

**User Story:** Como coordinador, quiero acceder a una pantalla de edición de mi programa académico, para poder actualizar su información desde mi dominio.

#### Acceptance Criteria

1. WHEN a Coordinator accesses the edit route for their coordinated Academic Program, THE Aurora16 SHALL display the Coordinator Edit View
2. THE Aurora16 SHALL validate that the authenticated Coordinator is assigned to the Academic Program being edited
3. THE Aurora16 SHALL prevent access if the Coordinator attempts to edit an Academic Program they do not coordinate
4. THE Aurora16 SHALL render the edit form with the current Academic Program data pre-populated

### Requirement INT-008-2

**User Story:** Como coordinador, quiero que la pantalla de edición tenga la misma UI que la pantalla de admin, para mantener consistencia en la experiencia de uso.

#### Acceptance Criteria

1. THE Coordinator Edit View SHALL use the same form structure as the Admin Edit View
2. THE Coordinator Edit View SHALL use the same design system components and styles as the Admin Edit View
3. THE Coordinator Edit View SHALL maintain the same field layout and spacing as the Admin Edit View
4. THE Coordinator Edit View SHALL use the same Stimulus controllers for dynamic fields as the Admin Edit View

### Requirement INT-008-3

**User Story:** Como coordinador, quiero que los campos Organización, Coordinador Académico y Programa Activo no se muestren en mi vista de edición, para enfocarme solo en los campos que puedo gestionar.

#### Acceptance Criteria

1. THE Coordinator Edit View SHALL NOT display the organization_id field
2. THE Coordinator Edit View SHALL NOT display the coordinator_id field
3. THE Coordinator Edit View SHALL NOT display the active checkbox field
4. THE Coordinator Edit View SHALL display all other fields present in the Admin Edit View

### Requirement INT-008-4

**User Story:** Como coordinador, quiero poder agregar y eliminar Competencias Específicas igual que en admin, para gestionar las unidades de competencia del programa.

#### Acceptance Criteria

1. THE Coordinator Edit View SHALL display the Specific Competencies section with array-field controller
2. WHEN a Coordinator clicks "Agregar competencia", THE Aurora16 SHALL add a new Specific Competency input field
3. WHEN a Coordinator clicks the remove button on a Specific Competency, THE Aurora16 SHALL remove that field
4. THE Aurora16 SHALL save all Specific Competencies when the Coordinator submits the form

### Requirement INT-008-5

**User Story:** Como coordinador, quiero poder gestionar Competencias para la Empleabilidad igual que en admin, para definir las competencias transversales del programa.

#### Acceptance Criteria

1. THE Coordinator Edit View SHALL display the Employability Competencies section with employability-field controller
2. WHEN a Coordinator clicks "Agregar competencia de empleabilidad", THE Aurora16 SHALL add a new Employability Competency block with title and description fields
3. WHEN a Coordinator clicks the remove button on an Employability Competency, THE Aurora16 SHALL remove that block
4. THE Aurora16 SHALL save all Employability Competencies when the Coordinator submits the form

### Requirement INT-008-6

**User Story:** Como coordinador, quiero poder gestionar Ámbitos de Desempeño igual que en admin, para definir los contextos laborales del programa.

#### Acceptance Criteria

1. THE Coordinator Edit View SHALL display the Performance Scopes section with array-field controller
2. WHEN a Coordinator clicks "Agregar ámbito", THE Aurora16 SHALL add a new Performance Scope input field
3. WHEN a Coordinator clicks the remove button on a Performance Scope, THE Aurora16 SHALL remove that field
4. THE Aurora16 SHALL save all Performance Scopes when the Coordinator submits the form

### Requirement INT-008-7

**User Story:** Como coordinador, quiero poder guardar los cambios realizados en el programa académico, para actualizar la información del programa que coordino.

#### Acceptance Criteria

1. WHEN a Coordinator submits the edit form with valid data, THE Aurora16 SHALL update the Academic Program record
2. THE Aurora16 SHALL validate that only permitted fields are updated (excluding organization_id, coordinator_id, and active)
3. WHEN the update is successful, THE Aurora16 SHALL display a success message
4. WHEN the update is successful, THE Aurora16 SHALL redirect the Coordinator to an appropriate view
5. WHEN the update fails validation, THE Aurora16 SHALL display error messages and re-render the form

### Requirement INT-008-8

**User Story:** Como desarrollador, quiero que la implementación del coordinador mantenga la misma estructura visual que admin pero en su propio namespace, para mantener separación de responsabilidades entre roles.

#### Acceptance Criteria

1. THE Aurora16 SHALL implement a separate controller in the Coordinator namespace for Academic Program editing
2. THE Aurora16 SHALL implement separate views in the Coordinator namespace that replicate the Admin UI structure
3. THE Aurora16 SHALL use the same Stimulus controllers (array-field, employability-field) in the Coordinator views
4. THE Aurora16 SHALL use the same design system helpers and styles in the Coordinator views
5. THE Aurora16 SHALL implement controller logic that only permits updating fields accessible to coordinators
