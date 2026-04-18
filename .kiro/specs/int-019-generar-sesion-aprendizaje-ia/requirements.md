# Requirements Document

## Introduction

Este documento especifica los requisitos para implementar la generación automática de sesiones de aprendizaje con IA en Aurora16. La funcionalidad permitirá a los docentes generar sesiones de aprendizaje estructuradas desde el week card del syllabus, siguiendo el mismo patrón de interacción que el flujo actual de generación de syllabus: generación inicial con IA, visualización por secciones, regeneración de secciones específicas mediante instrucciones textuales, y actualización en tiempo real con Action Cable.

## Glossary

- **Aurora16**: Sistema de gestión curricular y planificación académica
- **Syllabus Week**: Semana del cronograma del sílabo (hasta 18 semanas)
- **Learning Session**: Sesión de aprendizaje asociada a una semana específica del syllabus
- **Week Card**: Componente visual que muestra la información de una semana en la vista del syllabus
- **Learning Session Section**: Sección de la sesión de aprendizaje (información general, secuencia didáctica, actividad de evaluación)
- **Didactic Sequence**: Secuencia didáctica con tres momentos: inicio, proceso y cierre
- **Evaluation Instrument**: Instrumento de evaluación (rúbrica o lista de cotejo)
- **LLM**: Large Language Model utilizado para generar contenido con IA
- **Action Cable**: Sistema de WebSockets de Rails para actualizaciones en tiempo real
- **Turbo Streams**: Mecanismo de Rails para actualizar parcialmente la UI mediante WebSockets
- **Teaching Assignment**: Asignación de un docente a una oferta de curso
- **Organization**: Institución educativa que posee configuraciones y templates

## Requirements

### Requirement INT-019-1

**User Story:** Como docente, quiero ver un botón "Generar Sesión de Aprendizaje" en el week card, para poder iniciar la generación automática de una sesión de aprendizaje con IA.

#### Acceptance Criteria

1. WHEN THE Aurora16 renders a Syllabus Week card, THE Aurora16 SHALL display a button labeled "Generar Sesión de Aprendizaje"
2. THE Aurora16 SHALL style the button with AI visual identity using the ai-500 color and ai-glow effect
3. THE Aurora16 SHALL replace the current static texts "Sesión de Aprendizaje", "En desarrollo", and "Ver sesión" with the new button
4. WHEN THE User clicks the button, THE Aurora16 SHALL navigate to the route /weeks/:weekId/learning_session
5. THE Aurora16 SHALL display the button only when no Learning Session exists for the week

### Requirement INT-019-2

**User Story:** Como docente, quiero que el sistema genere automáticamente una sesión de aprendizaje completa usando IA, para ahorrar tiempo en la planificación de mis clases.

#### Acceptance Criteria

1. WHEN THE User navigates to /weeks/:weekId/learning_session, THE Aurora16 SHALL create a new Learning Session record associated with the Syllabus Week
2. THE Aurora16 SHALL set the Learning Session status to "generating"
3. THE Aurora16 SHALL enqueue a background job to generate the Learning Session content using the LLM
4. THE Aurora16 SHALL retrieve context data from the Teaching Assignment, Syllabus, Organization, and Syllabus Week
5. THE Aurora16 SHALL construct a prompt using the generic template documented in the intent
6. THE Aurora16 SHALL send the prompt to the LLM and receive structured content
7. THE Aurora16 SHALL parse the LLM response into Learning Session Sections
8. WHEN THE generation completes successfully, THE Aurora16 SHALL update the Learning Session status to "completed"
9. IF THE generation fails, THEN THE Aurora16 SHALL update the Learning Session status to "failed" and log the error

### Requirement INT-019-3

**User Story:** Como docente, quiero que la sesión de aprendizaje generada incluya información general, secuencia didáctica y actividad de evaluación, para tener un documento completo y estructurado.

#### Acceptance Criteria

1. THE Aurora16 SHALL generate a Learning Session with at least three main sections: general information, didactic sequence, and evaluation activity
2. THE Aurora16 SHALL include in the general information section the session name and achievement indicator
3. THE Aurora16 SHALL generate the didactic sequence with three moments: inicio, proceso, and cierre
4. THE Aurora16 SHALL include for each didactic moment the strategy, enumerated activities, resources, and time in minutes
5. THE Aurora16 SHALL calculate time distribution based on the actual session duration from the Syllabus Week
6. THE Aurora16 SHALL generate the evaluation activity section with a table containing achievement indicator, technique, instrument, weight, and moment
7. THE Aurora16 SHALL include the appropriate evaluation instrument (rúbrica or lista de cotejo) based on the syllabus context

### Requirement INT-019-4

**User Story:** Como docente, quiero visualizar la sesión de aprendizaje generada organizada por secciones, para poder revisar fácilmente cada parte del documento.

#### Acceptance Criteria

1. THE Aurora16 SHALL render the Learning Session view with the same layout pattern as the Syllabus show view
2. THE Aurora16 SHALL display each Learning Session Section in a card with section type label and content
3. THE Aurora16 SHALL order sections by position
4. THE Aurora16 SHALL display section status (pending, generating, completed, error) with appropriate visual indicators
5. THE Aurora16 SHALL use the same design system components and styling as the Syllabus view
6. THE Aurora16 SHALL display a loading state while sections are being generated

### Requirement INT-019-5

**User Story:** Como docente, quiero regenerar una sección específica de la sesión de aprendizaje proporcionando instrucciones textuales, para ajustar el contenido sin regenerar todo el documento.

#### Acceptance Criteria

1. WHEN THE User views a completed Learning Session Section, THE Aurora16 SHALL display a "Regenerar" button
2. WHEN THE User clicks the regenerate button, THE Aurora16 SHALL display a modal with a text input for instructions
3. WHEN THE User submits regeneration instructions, THE Aurora16 SHALL enqueue a background job to regenerate only that section
4. THE Aurora16 SHALL update the section status to "generating"
5. THE Aurora16 SHALL send the original section content, user instructions, and context data to the LLM
6. THE Aurora16 SHALL replace only the specified section content with the new LLM response
7. WHEN THE regeneration completes, THE Aurora16 SHALL update the section status to "completed" and set the edited_at timestamp
8. THE Aurora16 SHALL maintain the same regeneration pattern as the Syllabus section regeneration

### Requirement INT-019-6

**User Story:** Como docente, quiero ver las actualizaciones de la sesión de aprendizaje en tiempo real mientras se genera, para saber el progreso sin necesidad de recargar la página.

#### Acceptance Criteria

1. WHEN THE Aurora16 generates or regenerates a Learning Session Section, THE Aurora16 SHALL broadcast updates via Turbo Streams
2. THE Aurora16 SHALL subscribe the Learning Session view to the appropriate Action Cable channel
3. WHEN THE section status changes, THE Aurora16 SHALL update the UI in real-time without page reload
4. WHEN THE section content is generated, THE Aurora16 SHALL replace the section card content in real-time
5. THE Aurora16 SHALL use the same Action Cable pattern as the Syllabus generation
6. THE Aurora16 SHALL display error messages in real-time if generation fails

### Requirement INT-019-7

**User Story:** Como desarrollador, quiero que el sistema obtenga automáticamente el contexto necesario desde el curso y syllabus existente, para evitar hardcodear datos institucionales en el prompt.

#### Acceptance Criteria

1. THE Aurora16 SHALL retrieve Organization data from the Teaching Assignment relationship
2. THE Aurora16 SHALL retrieve Syllabus data from the Syllabus Week relationship
3. THE Aurora16 SHALL retrieve Didactic Unit data from the Course Offering relationship
4. THE Aurora16 SHALL retrieve session-specific data from the Syllabus Week (learning_session, capacity_indicator, evaluation_instrument)
5. THE Aurora16 SHALL construct the LLM prompt dynamically using retrieved context data
6. THE Aurora16 SHALL NOT hardcode any organization-specific data in the prompt template
7. THE Aurora16 SHALL serialize context data in a format compatible with the prompt template

### Requirement INT-019-8

**User Story:** Como docente, quiero que la sesión de aprendizaje solo sea editable mediante regeneración de secciones, para mantener consistencia con el flujo de syllabus y evitar ediciones manuales que rompan la estructura.

#### Acceptance Criteria

1. THE Aurora16 SHALL NOT provide free-text editing capabilities for Learning Session content
2. THE Aurora16 SHALL allow modifications only through section regeneration with instructions
3. THE Aurora16 SHALL maintain the same editing restrictions as the Syllabus
4. THE Aurora16 SHALL display regeneration controls for each section
5. THE Aurora16 SHALL preserve the original structure and format during regeneration

### Requirement INT-019-9

**User Story:** Como administrador del sistema, quiero que el modelo de datos de Learning Session sea serializable y compatible con el flujo de syllabus, para reutilizar componentes y patrones existentes.

#### Acceptance Criteria

1. THE Aurora16 SHALL create a LearningSession model with fields: status, llm_model, generation_duration_seconds, completed_at
2. THE Aurora16 SHALL create a LearningSessionSection model with fields: section_type, position, status, content, error_message, generated_at, edited_at
3. THE Aurora16 SHALL define a belongs_to relationship from LearningSession to SyllabusWeek
4. THE Aurora16 SHALL define a has_many relationship from LearningSession to LearningSessionSection
5. THE Aurora16 SHALL define enums for status fields matching the Syllabus pattern
6. THE Aurora16 SHALL define section_type enum with values: general_info, didactic_sequence_inicio, didactic_sequence_proceso, didactic_sequence_cierre, evaluation_activity, evaluation_instrument
7. THE Aurora16 SHALL provide a to_context_data method for serializing data to the LLM prompt
