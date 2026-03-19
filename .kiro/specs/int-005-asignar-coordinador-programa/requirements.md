# Requirements Document

## Introduction

Este documento define los requerimientos para habilitar la asignación de coordinadores académicos a programas académicos en la aplicación Aurora16. Actualmente, el sistema cuenta con un rol de coordinador implementado (INT-004) y una gestión completa de programas académicos, pero no existe una relación formal entre coordinadores y programas. El objetivo es permitir que los administradores asignen un coordinador académico a cada programa, con la restricción de que un coordinador solo puede estar asignado a un programa a la vez. Esta funcionalidad se integra en la gestión existente de programas académicos sin alterar las capacidades ya implementadas. El alcance NO incluye la asignación de múltiples coordinadores a un mismo programa, flujos de aprobación, ni la gestión base de organizaciones o usuarios.

## Glossary

- **Coordinador**: Usuario regular con rol coordinator que puede ser asignado a un programa académico para gestionar tareas de coordinación
- **Academic Program**: Programa de estudios (carrera técnica) que puede tener un coordinador asignado
- **Aurora16**: La aplicación Rails de gestión curricular y planificación académica
- **Admin**: Usuario con privilegios administrativos completos que puede asignar coordinadores a programas
- **Organization**: Institución educativa que contiene múltiples programas académicos
- **User Model**: Modelo de usuario del sistema que incluye el rol coordinator
- **Coordinator Assignment**: Relación entre un coordinador y un programa académico
- **Uniqueness Constraint**: Restricción que garantiza que un coordinador solo puede estar asignado a un programa a la vez
- **Admin Curriculum Management**: Sección administrativa para gestionar la estructura curricular incluyendo programas académicos

## Requirements

### Requirement INT-005-1

**User Story:** Como administrador del sistema, quiero que el modelo Academic Program soporte la asignación de un coordinador, para poder establecer la relación entre coordinadores y programas académicos.

#### Acceptance Criteria

1. THE Academic Program Model SHALL include a coordinator_id attribute that references a User with coordinator role
2. THE Academic Program Model SHALL provide a belongs_to association to the coordinator User
3. THE Academic Program Model SHALL allow the coordinator_id to be optional as programs may not have a coordinator assigned initially
4. THE Academic Program Model SHALL provide a method to check if a program has a coordinator assigned
5. THE Academic Program Model SHALL delegate coordinator name and email to the associated User for display purposes

### Requirement INT-005-2

**User Story:** Como administrador del sistema, quiero que el sistema valide que un coordinador solo pueda estar asignado a un programa a la vez, para evitar conflictos de responsabilidad y sobrecarga de trabajo.

#### Acceptance Criteria

1. THE Academic Program Model SHALL validate that a coordinator_id is unique across all active programs
2. WHEN an Admin attempts to assign a coordinator already assigned to another program, THE Aurora16 SHALL reject the assignment and display an error message
3. THE Aurora16 SHALL display the name of the program to which the coordinator is currently assigned in the error message
4. THE Academic Program Model SHALL validate that the coordinator_id references a User with coordinator role when provided
5. THE Academic Program Model SHALL allow removing a coordinator assignment to enable reassignment to another program

### Requirement INT-005-3

**User Story:** Como administrador del sistema, quiero ver un campo de selección de coordinador en el formulario de edición de programa académico, para poder asignar o cambiar el coordinador del programa.

#### Acceptance Criteria

1. THE Admin Academic Programs Edit Form SHALL display a select field for coordinator assignment
2. THE Coordinator Select Field SHALL list all users with coordinator role ordered alphabetically by name
3. THE Coordinator Select Field SHALL display the coordinator full name and email for identification
4. THE Coordinator Select Field SHALL include a blank option to allow removing coordinator assignment
5. THE Coordinator Select Field SHALL pre-select the currently assigned coordinator when editing an existing program
6. WHEN an Admin selects a coordinator already assigned to another program, THE Aurora16 SHALL display a validation error after form submission

### Requirement INT-005-4

**User Story:** Como administrador del sistema, quiero ver el coordinador asignado en la vista de detalle del programa académico, para verificar rápidamente quién es el responsable del programa.

#### Acceptance Criteria

1. THE Admin Academic Programs Show View SHALL display the assigned coordinator name and email when a coordinator is assigned
2. THE Admin Academic Programs Show View SHALL display a message indicating no coordinator assigned when coordinator_id is null
3. THE Admin Academic Programs Show View SHALL provide a link to edit the program to change the coordinator assignment
4. THE Coordinator Information SHALL be displayed in a dedicated section consistent with the design system
5. THE Coordinator Information SHALL use the same card-based layout as other program details

### Requirement INT-005-5

**User Story:** Como administrador del sistema, quiero ver el coordinador asignado en la lista de programas académicos, para tener una vista general de las asignaciones sin necesidad de entrar al detalle de cada programa.

#### Acceptance Criteria

1. THE Admin Academic Programs Index View SHALL display the coordinator name in a dedicated column for each program
2. THE Admin Academic Programs Index View SHALL display a dash or empty indicator when no coordinator is assigned
3. THE Coordinator Column SHALL be sortable to group programs by coordinator
4. THE Coordinator Name SHALL be displayed as a text label without requiring additional clicks
5. THE Admin Academic Programs Index View SHALL maintain responsive design when adding the coordinator column

### Requirement INT-005-6

**User Story:** Como coordinador asignado a un programa, quiero que el sistema me asocie automáticamente con el programa, para que futuras funcionalidades puedan usar esta relación sin configuración adicional.

#### Acceptance Criteria

1. THE User Model SHALL provide a has_one association to academic_program as coordinator
2. THE User Model SHALL provide a method to retrieve the assigned academic program for a coordinator
3. THE User Model SHALL provide a scope to query coordinators without assigned programs
4. THE User Model SHALL provide a scope to query coordinators with assigned programs
5. THE Aurora16 SHALL maintain referential integrity when a coordinator user is deleted by nullifying the coordinator_id in the associated program

### Requirement INT-005-7

**User Story:** Como administrador del sistema, quiero recibir confirmación visual cuando asigno o cambio el coordinador de un programa, para saber que la operación se completó exitosamente.

#### Acceptance Criteria

1. WHEN an Admin successfully assigns a coordinator to a program, THE Aurora16 SHALL display a success message with the coordinator name
2. WHEN an Admin successfully removes a coordinator from a program, THE Aurora16 SHALL display a success message indicating the removal
3. WHEN an Admin attempts to assign a coordinator already assigned to another program, THE Aurora16 SHALL display an error message with the conflicting program name
4. THE Success Message SHALL use the design system success variant for visual consistency
5. THE Error Message SHALL use the design system error variant for visual consistency
