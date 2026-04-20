# Requirements Document

## Introduction

Este documento define los requisitos para implementar la generación con IA de la sección "IV. LISTA DE COTEJO" en las sesiones de aprendizaje de Aurora16. El objetivo es extender el patrón existente de generación con IA usado en las secciones de secuencia didáctica (INT-020) y actividades de evaluación (INT-021) para crear listas de cotejo estructuradas que permitan evaluar el logro de indicadores de aprendizaje.

La lista de cotejo es un instrumento de evaluación que permite verificar la presencia o ausencia de criterios específicos de desempeño. Esta sección debe generarse usando exactamente el mismo flujo, arquitectura y patrones que ya existen para las otras secciones generadas con IA, garantizando consistencia en la experiencia del usuario y máxima reutilización de código.

El sistema debe tomar como contexto principal la información del sílabo (indicadores de logro, capacidades), las actividades de evaluación ya generadas, y la secuencia didáctica para crear una lista de cotejo coherente con el contenido pedagógico de la sesión.

## Glossary

- **Aurora16**: Sistema de gestión curricular y planificación académica
- **Learning Session**: Vista de detalle de una sesión de aprendizaje correspondiente a una semana del sílabo
- **Syllabus Week**: Semana del cronograma del sílabo (1-18 semanas) - modelo `SyllabusWeek`
- **Syllabus**: Sílabo generado para un curso - modelo `Syllabus`
- **Checklist Section**: Sección IV. LISTA DE COTEJO de la sesión de aprendizaje
- **Checklist**: Lista de cotejo - instrumento de evaluación que verifica presencia/ausencia de criterios
- **Evaluation Criteria**: Criterios específicos de desempeño que se verifican en la lista de cotejo
- **Achievement Indicators**: Indicadores de logro que describen los desempeños esperados del estudiante
- **Evaluation Activities Section**: Sección III. ACTIVIDADES DE EVALUACIÓN ya generada con IA
- **Didactic Sequence Section**: Sección II. SECUENCIA DIDÁCTICA ya generada con IA
- **LLM**: Large Language Model usado para generación de contenido con IA
- **Section Generation Pattern**: Patrón arquitectónico implementado en INT-020 e INT-021 para generar secciones con IA
- **Section Regeneration**: Funcionalidad que permite regenerar una sección completa basándose en comentarios del usuario
- **Regeneration Comment**: Comentario o instrucción del usuario para ajustar el contenido generado
- **Syllabus Context**: Información del sílabo usada como contexto para la generación
- **Previous Sections Context**: Contenido de las secciones ya generadas (secuencia didáctica, actividades de evaluación)
- **Ruby LLM**: Librería Ruby para integración con modelos de lenguaje
- **Turbo Streams**: Tecnología de Hotwire para actualizaciones en tiempo real del UI
- **Job Queue**: Sistema de procesamiento asíncrono (Solid Queue) para tareas de generación con IA
- **LearningSessionGeneratorService**: Servicio que orquesta la generación de secciones de learning session
- **Design System Aurora16**: Sistema de diseño de Aurora16 con componentes y estilos predefinidos

## Requirements

### Requirement INT-022-1

**User Story:** Como docente, quiero generar la sección IV. LISTA DE COTEJO de mi sesión de aprendizaje usando IA, para obtener un instrumento de evaluación estructurado basado en los indicadores de logro y las actividades de evaluación de mi sesión.

#### Acceptance Criteria

1. THE Aurora16 SHALL provide a generation action for the Checklist Section in the Learning Session Detail View
2. WHEN THE User triggers the Checklist Section generation, THE Aurora16 SHALL use the same architectural pattern implemented for Didactic Sequence Section and Evaluation Activities Section generation
3. THE Aurora16 SHALL execute the generation process asynchronously using the existing LearningSessionGeneratorService
4. THE Aurora16 SHALL use the Syllabus Context as primary input for the LLM prompt
5. THE Aurora16 SHALL use the Previous Sections Context as secondary input for the LLM prompt

### Requirement INT-022-2

**User Story:** Como docente, quiero que la lista de cotejo generada se presente en formato de tabla estructurada, para visualizar claramente los criterios de evaluación y poder marcar su cumplimiento.

#### Acceptance Criteria

1. THE Aurora16 SHALL generate the Checklist Section as a simple table structure
2. THE Aurora16 SHALL include exactly three columns in the table: CRITERIOS DE EVALUACIÓN, SÍ, and NO
3. THE Aurora16 SHALL populate each row with Evaluation Criteria aligned with the Achievement Indicators from the Syllabus Context
4. THE Aurora16 SHALL render the table using HTML markup compatible with the Design System Aurora16
5. THE Aurora16 SHALL apply responsive design classes to enable horizontal scrolling on mobile devices

### Requirement INT-022-3

**User Story:** Como docente, quiero que los criterios de evaluación en la lista de cotejo estén alineados con los indicadores de logro del sílabo, para mantener coherencia entre la planificación y la evaluación.

#### Acceptance Criteria

1. WHEN THE Aurora16 generates the Checklist Section, THE Aurora16 SHALL base the Evaluation Criteria on the session_indicators from the Syllabus Week
2. THE Aurora16 SHALL base the Evaluation Criteria on the capacity_indicator from the Syllabus Week
3. THE Aurora16 SHALL base the Evaluation Criteria on the indicators array from the Didactic Unit
4. THE Aurora16 SHALL generate between 5 and 12 Evaluation Criteria per checklist
5. THE Aurora16 SHALL use clear, concrete, observable, and measurable language for Evaluation Criteria

### Requirement INT-022-4

**User Story:** Como docente, quiero que la lista de cotejo esté alineada con las actividades de evaluación ya generadas, para asegurar coherencia entre los instrumentos y las actividades planificadas.

#### Acceptance Criteria

1. WHEN THE Aurora16 generates the Checklist Section, THE Aurora16 SHALL include the content of the Evaluation Activities Section in the LLM prompt
2. THE Aurora16 SHALL generate Evaluation Criteria that align with the evaluation techniques and instruments specified in the Evaluation Activities Section
3. THE Aurora16 SHALL ensure the Evaluation Criteria are observable and verifiable during the evaluation activities
4. THE Aurora16 SHALL maintain consistency between the Achievement Indicators in both sections
5. THE Aurora16 SHALL avoid generating criteria that contradict or duplicate the Evaluation Activities Section

### Requirement INT-022-5

**User Story:** Como docente, quiero que la lista de cotejo esté alineada con la secuencia didáctica ya generada, para asegurar que los criterios evalúen lo que se enseñó en la sesión.

#### Acceptance Criteria

1. WHEN THE Aurora16 generates the Checklist Section, THE Aurora16 SHALL include the content of the Didactic Sequence Section in the LLM prompt
2. THE Aurora16 SHALL generate Evaluation Criteria that align with the learning activities and content taught in the Didactic Sequence Section
3. THE Aurora16 SHALL ensure the Evaluation Criteria are achievable based on the learning activities described in the Didactic Sequence Section
4. THE Aurora16 SHALL maintain consistency between the learning objectives and the evaluation criteria
5. THE Aurora16 SHALL avoid generating criteria that require knowledge or skills not covered in the Didactic Sequence Section

### Requirement INT-022-6

**User Story:** Como docente, quiero que los criterios de evaluación sean observables y verificables, para poder marcar claramente si el estudiante cumple o no con cada criterio.

#### Acceptance Criteria

1. THE Aurora16 SHALL generate Evaluation Criteria using observable and verifiable language
2. THE Aurora16 SHALL avoid generating criteria with ambiguous or subjective terms
3. THE Aurora16 SHALL generate criteria that describe specific behaviors or products
4. THE Aurora16 SHALL generate criteria that can be verified with a binary response (SÍ or NO)
5. THE Aurora16 SHALL use action verbs that describe observable behaviors

### Requirement INT-022-7

**User Story:** Como docente, quiero que la lista de cotejo incluya columnas para marcar SÍ o NO, para poder registrar fácilmente el cumplimiento de cada criterio durante la evaluación.

#### Acceptance Criteria

1. THE Aurora16 SHALL include a SÍ column in the Checklist table
2. THE Aurora16 SHALL include a NO column in the Checklist table
3. THE Aurora16 SHALL render the SÍ and NO columns as empty cells for manual marking
4. THE Aurora16 SHALL apply consistent styling to the SÍ and NO columns
5. THE Aurora16 SHALL ensure the SÍ and NO columns are clearly distinguishable from the criteria column

### Requirement INT-022-8

**User Story:** Como docente, quiero que la generación de la lista de cotejo use el mismo prompt pattern que las otras secciones, para mantener consistencia en la calidad y estructura del contenido generado.

#### Acceptance Criteria

1. THE Aurora16 SHALL construct the LLM prompt using the same structure and format as Didactic Sequence and Evaluation Activities prompts
2. THE Aurora16 SHALL include clear instructions in the prompt to generate only a table structure
3. THE Aurora16 SHALL include the Syllabus Context in the prompt with indicators, capacities, and content description
4. THE Aurora16 SHALL include the Previous Sections Context in the prompt with Didactic Sequence and Evaluation Activities content
5. THE Aurora16 SHALL instruct the LLM to use pedagogical, clear, and operational tone
6. THE Aurora16 SHALL instruct the LLM to NOT add explanatory text outside the table structure
7. THE Aurora16 SHALL instruct the LLM to generate between 5 and 12 Evaluation Criteria

### Requirement INT-022-9

**User Story:** Como docente, quiero regenerar la sección de lista de cotejo con comentarios específicos, para ajustar los criterios de evaluación según mis necesidades pedagógicas.

#### Acceptance Criteria

1. THE Aurora16 SHALL provide a regeneration action for the Checklist Section
2. WHEN THE User triggers regeneration with a Regeneration Comment, THE Aurora16 SHALL use the same regeneration pattern implemented for other sections
3. THE Aurora16 SHALL include the current section content in the regeneration prompt
4. THE Aurora16 SHALL include the Regeneration Comment in the regeneration prompt
5. THE Aurora16 SHALL include the Syllabus Context in the regeneration prompt
6. THE Aurora16 SHALL include the Previous Sections Context in the regeneration prompt
7. THE Aurora16 SHALL instruct the LLM to adjust the content according to the Regeneration Comment while maintaining coherence with the Syllabus Context and Previous Sections Context
8. THE Aurora16 SHALL instruct the LLM to maintain the three-column table structure

### Requirement INT-022-10

**User Story:** Como docente, quiero recibir feedback en tiempo real durante la generación y regeneración, para saber el estado del proceso y cuándo el contenido está listo.

#### Acceptance Criteria

1. WHEN THE Aurora16 starts generating the Checklist Section, THE Aurora16 SHALL update the UI status to "generating" using Turbo Streams
2. WHEN THE Aurora16 completes the generation successfully, THE Aurora16 SHALL update the UI with the generated content using Turbo Streams
3. IF THE generation fails, THEN THE Aurora16 SHALL display an error message to the User using Turbo Streams
4. THE Aurora16 SHALL use the same Turbo Streams broadcast pattern implemented for other sections
5. THE Aurora16 SHALL provide visual feedback consistent with the Design System Aurora16

### Requirement INT-022-11

**User Story:** Como desarrollador, quiero que la implementación reutilice completamente la infraestructura existente de generación de secciones, para mantener consistencia arquitectónica y evitar duplicación de código.

#### Acceptance Criteria

1. THE Aurora16 SHALL reuse the existing LearningSessionGeneratorService without creating new services
2. THE Aurora16 SHALL extend SyllabusServices::Prompts with a new method for checklist
3. THE Aurora16 SHALL reuse the existing LearningSessionServices::Broadcaster without modifications
4. THE Aurora16 SHALL follow the same Controller action pattern used for other sections
5. THE Aurora16 SHALL follow the same error handling pattern used for other sections
6. THE Aurora16 SHALL NOT introduce alternative or parallel flows different from the Section Generation Pattern

### Requirement INT-022-12

**User Story:** Como docente, quiero que la sección de lista de cotejo se integre visualmente con el resto de la sesión de aprendizaje, para tener una experiencia consistente y profesional.

#### Acceptance Criteria

1. THE Aurora16 SHALL display the Checklist Section as the fourth section in the Learning Session Detail View
2. THE Aurora16 SHALL use the same section_block partial pattern used for other sections
3. THE Aurora16 SHALL apply Design System table styling with border-neutral-200 borders and rounded-lg corners
4. THE Aurora16 SHALL use responsive design classes consistent with other sections
5. THE Aurora16 SHALL maintain visual hierarchy consistent with the Design System Aurora16
