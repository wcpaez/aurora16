# Requirements Document

## Introduction

Este documento define los requisitos para implementar la generación con IA de la sección "II. SECUENCIA DIDÁCTICA" en las sesiones de aprendizaje de Aurora16. El objetivo es extender el patrón existente de generación con IA usado en sílabos para crear contenido pedagógico estructurado en formato de tabla, con soporte completo para regeneración mediante comentarios del usuario.

La secuencia didáctica es una sección crítica de la sesión de aprendizaje que describe las actividades pedagógicas organizadas en tres momentos: INICIO, PROCESO y CIERRE. Esta sección debe generarse usando el mismo flujo, arquitectura y patrones de prompts que ya existen para las secciones del sílabo, garantizando consistencia en la experiencia del usuario y reutilización de la infraestructura existente.

El sistema debe tomar como contexto principal la información del sílabo (competencias, capacidades, indicadores, contenidos) y generar una tabla estructurada con estrategias de enseñanza-aprendizaje, recursos/herramientas y tiempos para cada momento pedagógico.

## Glossary

- **Aurora16**: Sistema de gestión curricular y planificación académica
- **Learning Session**: Vista de detalle de una sesión de aprendizaje correspondiente a una semana del sílabo
- **Syllabus Week**: Semana del cronograma del sílabo (1-18 semanas) - modelo `SyllabusWeek`
- **Syllabus**: Sílabo generado para un curso - modelo `Syllabus`
- **Didactic Sequence Section**: Sección II. SECUENCIA DIDÁCTICA de la sesión de aprendizaje
- **Pedagogical Moments**: Fases estructuradas de la sesión (INICIO, PROCESO, CIERRE)
- **Teaching-Learning Strategies**: Actividades y metodologías pedagógicas para cada momento
- **LLM**: Large Language Model usado para generación de contenido con IA
- **Syllabus Generation Pattern**: Patrón arquitectónico existente en Aurora16 para generar secciones de sílabo con IA
- **Section Regeneration**: Funcionalidad existente que permite regenerar una sección específica basándose en comentarios del usuario
- **Regeneration Comment**: Comentario o instrucción del usuario para ajustar el contenido generado
- **Syllabus Context**: Información del sílabo usada como contexto para la generación (competencias, capacidades, indicadores, contenidos, recursos)
- **Ruby LLM**: Librería Ruby para integración con modelos de lenguaje
- **Turbo Streams**: Tecnología de Hotwire para actualizaciones en tiempo real del UI
- **Job Queue**: Sistema de procesamiento asíncrono (Solid Queue) para tareas de generación con IA

## Requirements

### Requirement INT-020-1

**User Story:** Como docente, quiero generar la sección II. SECUENCIA DIDÁCTICA de mi sesión de aprendizaje usando IA, para obtener una propuesta pedagógica estructurada basada en el contenido de mi sílabo.

#### Acceptance Criteria

1. THE Aurora16 SHALL provide a generation action for the Didactic Sequence Section in the Learning Session Detail View
2. WHEN THE User triggers the Didactic Sequence Section generation, THE Aurora16 SHALL use the same architectural pattern implemented for Syllabus Section generation
3. THE Aurora16 SHALL execute the generation process asynchronously using the Job Queue
4. THE Aurora16 SHALL use the Syllabus Context as primary input for the LLM prompt
5. THE Aurora16 SHALL generate content that includes the three Pedagogical Moments: INICIO, PROCESO, and CIERRE

### Requirement INT-020-2

**User Story:** Como docente, quiero que la secuencia didáctica generada se presente en formato de tabla estructurada, para visualizar claramente las actividades, recursos y tiempos de cada momento pedagógico.

#### Acceptance Criteria

1. THE Aurora16 SHALL generate the Didactic Sequence Section as a simple table structure
2. THE Aurora16 SHALL include exactly four columns in the table: MOMENTOS, ESTRATEGIAS DE ENSEÑANZA – APRENDIZAJE, RECURSOS / HERRAMIENTAS, and TIEMPO
3. THE Aurora16 SHALL include exactly three rows for the Pedagogical Moments: INICIO, PROCESO, and CIERRE
4. THE Aurora16 SHALL populate each row with teaching-learning strategies, resources/tools, and time allocation
5. THE Aurora16 SHALL render the table using HTML markup compatible with the Design System Aurora16

### Requirement INT-020-3

**User Story:** Como docente, quiero que el contenido generado para el momento INICIO sea pedagógicamente apropiado, para activar conocimientos previos y motivar a los estudiantes.

#### Acceptance Criteria

1. WHEN THE Aurora16 generates content for the INICIO moment, THE Aurora16 SHALL include motivational activities
2. THE Aurora16 SHALL include activities for recovering prior knowledge (saberes previos)
3. THE Aurora16 SHALL include activities for generating cognitive conflict (conflicto cognitivo)
4. THE Aurora16 SHALL base the INICIO activities on the learning objectives and competencies from the Syllabus Context
5. THE Aurora16 SHALL use clear, concrete, and pedagogically appropriate language

### Requirement INT-020-4

**User Story:** Como docente, quiero que el contenido generado para el momento PROCESO sea pedagógicamente apropiado, para facilitar la construcción del aprendizaje y el desarrollo de competencias.

#### Acceptance Criteria

1. WHEN THE Aurora16 generates content for the PROCESO moment, THE Aurora16 SHALL include activities for knowledge construction
2. THE Aurora16 SHALL include activities for skill development aligned with the Syllabus Context
3. THE Aurora16 SHALL include teacher guidance and accompaniment strategies
4. THE Aurora16 SHALL base the PROCESO activities on the capacity indicators and session indicators from the Syllabus Week
5. THE Aurora16 SHALL suggest appropriate resources and tools for the learning activities

### Requirement INT-020-5

**User Story:** Como docente, quiero que el contenido generado para el momento CIERRE sea pedagógicamente apropiado, para consolidar el aprendizaje y promover la reflexión metacognitiva.

#### Acceptance Criteria

1. WHEN THE Aurora16 generates content for the CIERRE moment, THE Aurora16 SHALL include reflection activities
2. THE Aurora16 SHALL include metacognitive activities for students to evaluate their own learning
3. THE Aurora16 SHALL include synthesis activities to consolidate key concepts
4. THE Aurora16 SHALL align the CIERRE activities with the learning objectives from the Syllabus Context
5. THE Aurora16 SHALL NOT include evaluation activities or assessment rubrics in the CIERRE moment

### Requirement INT-020-6

**User Story:** Como docente, quiero que la generación de la secuencia didáctica use el mismo prompt pattern que el sílabo, para mantener consistencia en la calidad y estructura del contenido generado.

#### Acceptance Criteria

1. THE Aurora16 SHALL construct the LLM prompt using the same structure and format as Syllabus Section prompts
2. THE Aurora16 SHALL include clear instructions in the prompt to generate only a table structure
3. THE Aurora16 SHALL include the Syllabus Context in the prompt with competencies, capacities, indicators, content description, and resources
4. THE Aurora16 SHALL instruct the LLM to use pedagogical, clear, and operational tone
5. THE Aurora16 SHALL instruct the LLM to NOT generate evaluation activities or assessment rubrics
6. THE Aurora16 SHALL instruct the LLM to NOT add explanatory text outside the table structure

### Requirement INT-020-7

**User Story:** Como docente, quiero regenerar la sección de secuencia didáctica con comentarios específicos, para ajustar el contenido generado según mis necesidades pedagógicas.

#### Acceptance Criteria

1. THE Aurora16 SHALL provide a regeneration action for the Didactic Sequence Section
2. WHEN THE User triggers regeneration with a Regeneration Comment, THE Aurora16 SHALL use the same regeneration pattern implemented for Syllabus Sections
3. THE Aurora16 SHALL include the current section content in the regeneration prompt
4. THE Aurora16 SHALL include the Regeneration Comment in the regeneration prompt
5. THE Aurora16 SHALL include the Syllabus Context in the regeneration prompt
6. THE Aurora16 SHALL instruct the LLM to adjust the content according to the Regeneration Comment while maintaining coherence with the Syllabus Context
7. THE Aurora16 SHALL instruct the LLM to maintain the three Pedagogical Moments and four-column structure

### Requirement INT-020-8

**User Story:** Como docente, quiero recibir feedback en tiempo real durante la generación y regeneración, para saber el estado del proceso y cuándo el contenido está listo.

#### Acceptance Criteria

1. WHEN THE Aurora16 starts generating the Didactic Sequence Section, THE Aurora16 SHALL update the UI status to "generating" using Turbo Streams
2. WHEN THE Aurora16 completes the generation successfully, THE Aurora16 SHALL update the UI with the generated content using Turbo Streams
3. IF THE generation fails, THEN THE Aurora16 SHALL display an error message to the User using Turbo Streams
4. THE Aurora16 SHALL use the same Turbo Streams broadcast pattern implemented for Syllabus Section generation
5. THE Aurora16 SHALL provide visual feedback consistent with the Design System Aurora16

### Requirement INT-020-9

**User Story:** Como desarrollador, quiero que la implementación reutilice la infraestructura existente de generación de sílabos, para mantener consistencia arquitectónica y evitar duplicación de código.

#### Acceptance Criteria

1. THE Aurora16 SHALL reuse the same Job class pattern used for Syllabus Section generation
2. THE Aurora16 SHALL reuse the same Service class pattern used for Syllabus Section generation
3. THE Aurora16 SHALL reuse the same Controller action pattern used for Syllabus Section regeneration
4. THE Aurora16 SHALL reuse the same Turbo Streams broadcast mechanism used for Syllabus Sections
5. THE Aurora16 SHALL follow the same error handling pattern used for Syllabus Section generation
6. THE Aurora16 SHALL NOT introduce alternative or parallel flows different from the Syllabus Generation Pattern

### Requirement INT-020-10

**User Story:** Como docente, quiero que la secuencia didáctica generada se integre visualmente con el resto de la sesión de aprendizaje, para tener una experiencia consistente y profesional.

#### Acceptance Criteria

1. THE Aurora16 SHALL display the Didactic Sequence Section as the second section in the Learning Session Detail View
2. THE Aurora16 SHALL use the same section_block partial pattern used for other Learning Session sections
3. THE Aurora16 SHALL apply Design System table styling with border-neutral-200 borders and rounded-lg corners
4. THE Aurora16 SHALL use responsive design classes to enable horizontal scrolling on mobile devices
5. THE Aurora16 SHALL maintain visual hierarchy consistent with the Design System Aurora16
