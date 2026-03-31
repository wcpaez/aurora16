# Requirements Document

## Introduction

Este documento define los requisitos para mejorar el dashboard de coordinador en Aurora16. El objetivo es eliminar elementos placeholder sin funcionalidad y enriquecer la cabecera del programa académico con información relevante sobre competencias y ámbitos de desempeño, presentada de forma resumida y expandible.

## Glossary

- **Dashboard de Coordinador**: Vista principal del coordinador que muestra información del programa académico asignado y sus planes curriculares.
- **Academic Program**: Programa académico (carrera técnica) que contiene competencias específicas, competencias para la empleabilidad y ámbitos de desempeño.
- **Competencias Específicas**: Unidades de competencia técnicas específicas del programa académico, almacenadas en el campo JSONB `specific_competencies`.
- **Competencias para la Empleabilidad**: Competencias transversales para la empleabilidad, almacenadas en el campo JSONB `employability_competencies`.
- **Ámbitos de Desempeño**: Áreas o contextos donde el egresado puede desempeñarse profesionalmente, almacenadas en el campo JSONB `performance_scopes`.
- **Placeholder Cards**: Tarjetas con contenido "Próximamente" que no tienen funcionalidad implementada.
- **Collapsible Section**: Componente UI que permite expandir y contraer contenido al hacer click.
- **Aurora16**: Sistema de gestión curricular y planificación académica.

## Requirements

### Requirement INT-014-1

**User Story:** Como coordinador, quiero ver un dashboard limpio sin elementos placeholder, para enfocarme en la información y funcionalidades realmente disponibles.

#### Acceptance Criteria

1. THE Aurora16 SHALL remove all placeholder cards labeled "Próximamente" from the Coordinator Dashboard
2. THE Aurora16 SHALL remove the informational message section labeled "Sección en desarrollo" from the Coordinator Dashboard
3. WHEN a Coordinator accesses the Dashboard, THE Aurora16 SHALL display only functional sections with real data

### Requirement INT-014-2

**User Story:** Como coordinador, quiero ver un resumen de las competencias y ámbitos de desempeño de mi programa, para tener una visión rápida de la información clave sin navegar a otras secciones.

#### Acceptance Criteria

1. THE Aurora16 SHALL display the total count of Competencias Específicas in the Academic Program header section
2. THE Aurora16 SHALL display the total count of Competencias para la Empleabilidad in the Academic Program header section
3. THE Aurora16 SHALL display the total count of Ámbitos de Desempeño in the Academic Program header section
4. WHEN an Academic Program has zero items in any category, THE Aurora16 SHALL display "0" as the count for that category

### Requirement INT-014-3

**User Story:** Como coordinador, quiero poder expandir cada categoría de competencias para ver su detalle completo, para consultar la información específica cuando la necesite sin saturar la vista inicial.

#### Acceptance Criteria

1. WHEN a Coordinator clicks on a competency category summary, THE Aurora16 SHALL expand the section to show the detailed list
2. WHEN a Coordinator clicks on an expanded competency category, THE Aurora16 SHALL collapse the section to show only the summary
3. THE Aurora16 SHALL display the full content of each Competencia Específica item when the section is expanded
4. THE Aurora16 SHALL display the full content of each Competencia para la Empleabilidad item when the section is expanded
5. THE Aurora16 SHALL display the full content of each Ámbito de Desempeño item when the section is expanded

### Requirement INT-014-4

**User Story:** Como coordinador, quiero ver un mensaje claro cuando una categoría no tiene datos, para entender que la categoría está vacía y no que hay un error en el sistema.

#### Acceptance Criteria

1. WHEN a competency category has zero items and is expanded, THE Aurora16 SHALL display an empty state message
2. THE Aurora16 SHALL use consistent empty state styling across all competency categories
3. THE Aurora16 SHALL maintain the collapsible functionality even when a category is empty

### Requirement INT-014-5

**User Story:** Como coordinador, quiero que la información de competencias se integre visualmente con el diseño actual del dashboard, para mantener una experiencia consistente y profesional.

#### Acceptance Criteria

1. THE Aurora16 SHALL use the existing Aurora16 Design System components for the competency sections
2. THE Aurora16 SHALL maintain the current card-based layout style for the Academic Program header
3. THE Aurora16 SHALL use consistent spacing and typography with the rest of the Coordinator Dashboard
4. THE Aurora16 SHALL ensure the competency sections are responsive and display correctly on desktop viewports
