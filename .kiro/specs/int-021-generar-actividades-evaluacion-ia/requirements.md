# Requirements Document

## Introduction

Este documento define los requisitos para implementar la generación con IA de la sección "III. ACTIVIDADES DE EVALUACIÓN" en las sesiones de aprendizaje de Aurora16. El objetivo es extender el patrón existente de generación con IA usado en la sección de secuencia didáctica (INT-020) para crear contenido de evaluación estructurado en formato de tabla.

La sección de actividades de evaluación es crítica para la sesión de aprendizaje, ya que define cómo se evaluará el logro de los indicadores de aprendizaje. Esta sección debe generarse usando exactamente el mismo flujo, arquitectura y patrones que ya existen para la secuencia didáctica, garantizando consistencia en la experiencia del usuario y máxima reutilización de código.

El sistema debe tomar como contexto principal la información del sílabo (indicadores de logro, capacidades, instrumentos de evaluación) y la semana específica para generar una tabla estructurada con indicadores de logro, técnicas de evaluación, instrumentos, peso/porcentaje y momento de aplicación.

## Glossary

- **Aurora16**: Sistema de gestión curricular y planificación académica
- **Learning Session**: Vista de detalle de una sesión de aprendizaje correspondiente a una semana del sílabo
- **Syllabus Week**: Semana del cronograma del sílabo (1-18 semanas) - modelo `SyllabusWeek`
- **Syllabus**: Sílabo generado para un curso - modelo `Syllabus`
- **Evaluation Activities Section**: Sección III. ACTIVIDADES DE EVALUACIÓN de la sesión de aprendizaje
- **Achievement Indicators**: Indicadores de logro que describen los desempeños esperados del estudiante
- **Evaluation Techniques**: Métodos o técnicas para evaluar el aprendizaje (observación, prueba escrita, exposición, etc.)
- **Evaluation Instruments**: Herramientas específicas para evaluar (lista de cotejo, rúbrica, examen, etc.)
- **Evaluation Moment**: Momento en que se aplica la evaluación (inicio, proceso, cierre)
- **Weight/Percentage**: Peso o porcentaje que representa la actividad en la evaluación total
- **LLM**: Large Language Model usado para generación de contenido con IA
- **Didactic Sequence Pattern**: Patrón arquitectónico implementado en INT-020 para generar secciones con IA
- **Section Regeneration**: Funcionalidad que permite regenerar una sección completa basándose en comentarios del usuario
- **Regeneration Comment**: Comentario o instrucción del usuario para ajustar el contenido generado
- **Syllabus Context**: Información del sílabo usada como contexto para la generación
- **Ruby LLM**: Librería Ruby para integración con modelos de lenguaje
- **Turbo Streams**: Tecnología de Hotwire para actualizaciones en tiempo real del UI
- **Job Queue**: Sistema de procesamiento asíncrono (Solid Queue) para tareas de generación con IA
- **LearningSessionSectionGenerationJob**: Job existente que procesa la generación de secciones de learning session

## Requirements

### Requirement INT-021-1

**User Story:** Como docente, quiero generar la sección III. ACTIVIDADES DE EVALUACIÓN de mi sesión de aprendizaje usando IA, para obtener una propuesta de evaluación estructurada basada en los indicadores de logro de mi sílabo.

#### Acceptance Criteria

1. THE Aurora16 SHALL provide a generation action for the Evaluation Activities Section in the Learning Session Detail View
2. WHEN THE User triggers the Evaluation Activities Section generation, THE Aurora16 SHALL use the same architectural pattern implemented for Didactic Sequence Section generation
3. THE Aurora16 SHALL execute the generation process asynchronously using the existing LearningSessionSectionGenerationJob
4. THE Aurora16 SHALL use the Syllabus Context as primary input for the LLM prompt
5. THE Aurora16 SHALL generate content that includes Achievement Indicators aligned with the Syllabus Week

### Requirement INT-021-2

**User Story:** Como docente, quiero que las actividades de evaluación generadas se presenten en formato de tabla estructurada, para visualizar claramente los indicadores, técnicas, instrumentos, peso y momento de cada actividad.

#### Acceptance Criteria

1. THE Aurora16 SHALL generate the Evaluation Activities Section as a simple table structure
2. THE Aurora16 SHALL include exactly five columns in the table: INDICADOR DE LOGRO, TÉCNICAS, INSTRUMENTOS, PESO/PORCENTAJE, and MOMENTO
3. THE Aurora16 SHALL populate each row with evaluation activities aligned with the Achievement Indicators from the Syllabus Context
4. THE Aurora16 SHALL render the table using HTML markup compatible with the Design System Aurora16
5. THE Aurora16 SHALL apply responsive design classes to enable horizontal scrolling on mobile devices

### Requirement INT-021-3

**User Story:** Como docente, quiero que los indicadores de logro en la tabla de evaluación estén alineados con los indicadores del sílabo, para mantener coherencia entre la planificación y la evaluación.

#### Acceptance Criteria

1. WHEN THE Aurora16 generates the Evaluation Activities Section, THE Aurora16 SHALL base the Achievement Indicators on the session_indicators from the Syllabus Week
2. THE Aurora16 SHALL base the Achievement Indicators on the capacity_indicator from the Syllabus Week
3. THE Aurora16 SHALL base the Achievement Indicators on the indicators array from the Didactic Unit
4. THE Aurora16 SHALL generate between 2 and 5 evaluation activities per session
5. THE Aurora16 SHALL use clear, concrete, and measurable language for Achievement Indicators

### Requirement INT-021-4

**User Story:** Como docente, quiero que las técnicas de evaluación sugeridas sean pedagógicamente apropiadas, para aplicar métodos efectivos de evaluación del aprendizaje.

#### Acceptance Criteria

1. WHEN THE Aurora16 generates Evaluation Techniques, THE Aurora16 SHALL suggest techniques appropriate for the learning objectives
2. THE Aurora16 SHALL include a variety of techniques such as observation, written tests, oral presentations, practical demonstrations, or portfolios
3. THE Aurora16 SHALL align the techniques with the capacity_type from the Didactic Unit
4. THE Aurora16 SHALL use pedagogically sound and recognized evaluation techniques
5. THE Aurora16 SHALL avoid suggesting techniques that are not feasible in the educational context

### Requirement INT-021-5

**User Story:** Como docente, quiero que los instrumentos de evaluación sugeridos sean específicos y aplicables, para contar con herramientas concretas de evaluación.

#### Acceptance Criteria

1. WHEN THE Aurora16 generates Evaluation Instruments, THE Aurora16 SHALL suggest specific instruments aligned with the Evaluation Techniques
2. THE Aurora16 SHALL include instruments such as checklists, rubrics, written exams, observation guides, or self-assessment forms
3. THE Aurora16 SHALL base the instruments on the evaluation_instrument field from the Syllabus Week when available
4. THE Aurora16 SHALL ensure each instrument is appropriate for the Achievement Indicator being evaluated
5. THE Aurora16 SHALL use clear and specific names for instruments

### Requirement INT-021-6

**User Story:** Como docente, quiero que la tabla incluya el peso o porcentaje de cada actividad, para tener claridad sobre la ponderación de la evaluación.

#### Acceptance Criteria

1. THE Aurora16 SHALL include a Weight/Percentage column in the Evaluation Activities table
2. THE Aurora16 SHALL suggest percentage values that sum to 100% across all evaluation activities
3. THE Aurora16 SHALL distribute percentages proportionally based on the importance of each Achievement Indicator
4. THE Aurora16 SHALL use clear percentage format (e.g., "20%", "30%")
5. THE Aurora16 SHALL ensure percentages are realistic and pedagogically sound

### Requirement INT-021-7

**User Story:** Como docente, quiero que la tabla indique el momento de aplicación de cada evaluación, para planificar cuándo aplicar cada instrumento.

#### Acceptance Criteria

1. THE Aurora16 SHALL include an Evaluation Moment column in the Evaluation Activities table
2. THE Aurora16 SHALL suggest moments aligned with the pedagogical structure: INICIO, PROCESO, or CIERRE
3. THE Aurora16 SHALL distribute evaluation activities across different moments when appropriate
4. THE Aurora16 SHALL align the moment with the type of evaluation (diagnostic, formative, summative)
5. THE Aurora16 SHALL use clear and consistent terminology for moments

### Requirement INT-021-8

**User Story:** Como docente, quiero que la generación de actividades de evaluación use el mismo prompt pattern que la secuencia didáctica, para mantener consistencia en la calidad y estructura del contenido generado.

#### Acceptance Criteria

1. THE Aurora16 SHALL construct the LLM prompt using the same structure and format as Didactic Sequence prompts
2. THE Aurora16 SHALL include clear instructions in the prompt to generate only a table structure
3. THE Aurora16 SHALL include the Syllabus Context in the prompt with indicators, capacities, content description, and evaluation instruments
4. THE Aurora16 SHALL instruct the LLM to use pedagogical, clear, and operational tone
5. THE Aurora16 SHALL instruct the LLM to NOT add explanatory text outside the table structure
6. THE Aurora16 SHALL instruct the LLM to generate between 2 and 5 evaluation activities

### Requirement INT-021-9

**User Story:** Como docente, quiero regenerar la sección de actividades de evaluación con comentarios específicos, para ajustar el contenido generado según mis necesidades de evaluación.

#### Acceptance Criteria

1. THE Aurora16 SHALL provide a regeneration action for the Evaluation Activities Section
2. WHEN THE User triggers regeneration with a Regeneration Comment, THE Aurora16 SHALL use the same regeneration pattern implemented for Didactic Sequence Section
3. THE Aurora16 SHALL include the current section content in the regeneration prompt
4. THE Aurora16 SHALL include the Regeneration Comment in the regeneration prompt
5. THE Aurora16 SHALL include the Syllabus Context in the regeneration prompt
6. THE Aurora16 SHALL instruct the LLM to adjust the content according to the Regeneration Comment while maintaining coherence with the Syllabus Context
7. THE Aurora16 SHALL instruct the LLM to maintain the five-column table structure

### Requirement INT-021-10

**User Story:** Como docente, quiero recibir feedback en tiempo real durante la generación y regeneración, para saber el estado del proceso y cuándo el contenido está listo.

#### Acceptance Criteria

1. WHEN THE Aurora16 starts generating the Evaluation Activities Section, THE Aurora16 SHALL update the UI status to "generating" using Turbo Streams
2. WHEN THE Aurora16 completes the generation successfully, THE Aurora16 SHALL update the UI with the generated content using Turbo Streams
3. IF THE generation fails, THEN THE Aurora16 SHALL display an error message to the User using Turbo Streams
4. THE Aurora16 SHALL use the same Turbo Streams broadcast pattern implemented for Didactic Sequence Section
5. THE Aurora16 SHALL provide visual feedback consistent with the Design System Aurora16

### Requirement INT-021-11

**User Story:** Como desarrollador, quiero que la implementación reutilice completamente la infraestructura existente de secuencia didáctica, para mantener consistencia arquitectónica y evitar duplicación de código.

#### Acceptance Criteria

1. THE Aurora16 SHALL reuse the existing LearningSessionSectionGenerationJob without modifications
2. THE Aurora16 SHALL extend SyllabusServices::Prompts with a new method for evaluation activities
3. THE Aurora16 SHALL reuse the existing LearningSessionServices::Broadcaster without modifications
4. THE Aurora16 SHALL follow the same Controller action pattern used for Didactic Sequence Section
5. THE Aurora16 SHALL follow the same error handling pattern used for Didactic Sequence Section
6. THE Aurora16 SHALL NOT introduce alternative or parallel flows different from the Didactic Sequence Pattern

### Requirement INT-021-12

**User Story:** Como docente, quiero que la sección de actividades de evaluación se integre visualmente con el resto de la sesión de aprendizaje, para tener una experiencia consistente y profesional.

#### Acceptance Criteria

1. THE Aurora16 SHALL display the Evaluation Activities Section as the third section in the Learning Session Detail View
2. THE Aurora16 SHALL use the same section_block partial pattern used for Didactic Sequence Section
3. THE Aurora16 SHALL apply Design System table styling with border-neutral-200 borders and rounded-lg corners
4. THE Aurora16 SHALL use responsive design classes consistent with other sections
5. THE Aurora16 SHALL maintain visual hierarchy consistent with the Design System Aurora16
