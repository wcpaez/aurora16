# Requirements Document

## Introduction

Este documento define los requisitos para mostrar el programa académico asociado a un coordinador en el namespace coordinador de Aurora16. La funcionalidad permitirá a los coordinadores identificar rápidamente el programa académico del cual son responsables, o visualizar un mensaje apropiado cuando no tengan un programa asignado.

## Glossary

- **Aurora16**: Sistema de gestión curricular y planificación académica
- **Coordinator**: Usuario con rol de coordinador en el sistema
- **Academic Program**: Programa académico (carrera técnica) gestionado por una institución
- **Coordinator Dashboard**: Vista principal del namespace coordinador
- **Coordinated Program**: Programa académico asignado a un coordinador específico
- **Placeholder**: Mensaje informativo mostrado cuando no existe un programa académico asignado

## Requirements

### Requirement INT-006-1

**User Story:** Como coordinador, quiero ver el nombre del programa académico que coordino en mi dashboard, para identificar rápidamente mi contexto de trabajo.

#### Acceptance Criteria

1. WHEN a Coordinator with an assigned Academic Program accesses the Coordinator Dashboard, THE Aurora16 SHALL display the name of the Coordinated Program
2. THE Aurora16 SHALL retrieve the Coordinated Program information from the authenticated Coordinator's user record
3. THE Aurora16 SHALL display the Coordinated Program name in a prominent location within the Coordinator Dashboard
4. THE Aurora16 SHALL ensure the displayed Academic Program corresponds to the currently authenticated Coordinator

### Requirement INT-006-2

**User Story:** Como coordinador sin programa académico asignado, quiero ver un mensaje informativo en lugar de un error, para entender mi situación actual en el sistema.

#### Acceptance Criteria

1. WHEN a Coordinator without an assigned Academic Program accesses the Coordinator Dashboard, THE Aurora16 SHALL display a placeholder message
2. THE Aurora16 SHALL display the placeholder message "No tienes un programa académico asignado" when no Coordinated Program exists
3. THE Aurora16 SHALL render the placeholder message in a visually distinct style to indicate informational status
4. THE Aurora16 SHALL prevent application errors when the Coordinated Program association is null

### Requirement INT-006-3

**User Story:** Como desarrollador, quiero que la vista del coordinador maneje de forma segura la ausencia de programa académico, para evitar errores en producción.

#### Acceptance Criteria

1. THE Aurora16 SHALL validate the presence of a Coordinated Program before attempting to display its attributes
2. THE Aurora16 SHALL use safe navigation operators when accessing Coordinated Program attributes
3. THE Aurora16 SHALL render the Coordinator Dashboard successfully regardless of Coordinated Program presence
4. THE Aurora16 SHALL log no errors when a Coordinator without an assigned Academic Program accesses the dashboard
