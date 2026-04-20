# Requirements Document

## Introduction

Este documento define los requisitos para implementar la funcionalidad de regeneración completa de sesiones de aprendizaje con IA en Aurora16. La funcionalidad permitirá a los docentes regenerar todas las secciones de una sesión de aprendizaje siguiendo el mismo patrón visual y de interacción ya establecido en la regeneración de sílabos.

## Glossary

- **Aurora16**: Sistema de gestión curricular y planificación académica
- **Learning Session**: Sesión de aprendizaje asociada a una semana del cronograma del sílabo
- **Learning Session Section**: Sección individual de una sesión de aprendizaje (información general, secuencia didáctica, actividades de evaluación, lista de cotejo)
- **Syllabus**: Sílabo del curso que contiene el cronograma semanal
- **Regenerate Action**: Acción que permite regenerar todo el contenido con IA, reiniciando el estado de todas las secciones
- **Header Actions**: Área de acciones en el encabezado de la vista, ubicada en la parte superior derecha
- **Teaching Assignment**: Asignación de un docente a un curso (también llamado "course")
- **Draft Status**: Estado de revisión que permite edición (review_status: draft)
- **Finalized Status**: Estado de revisión que no permite edición (review_status: finalized)

## Requirements

### Requirement INT-023-1

**User Story:** Como docente, quiero tener un botón de "Regenerar sesión de aprendizaje" en la vista de sesión de aprendizaje, para poder regenerar todo el contenido con IA cuando lo necesite.

#### Acceptance Criteria

1. WHEN a Teacher views a Learning Session in draft status, THE Aurora16 SHALL display a "Regenerar sesión de aprendizaje" button in the Header Actions area
2. THE Aurora16 SHALL position the regenerate button in the same relative location as the regenerate button in Syllabus view
3. WHEN a Teacher views a Learning Session in finalized status, THE Aurora16 SHALL NOT display the regenerate button
4. WHEN the Teaching Assignment is marked as finished, THE Aurora16 SHALL NOT display the regenerate button

### Requirement INT-023-2

**User Story:** Como docente, quiero que el botón de regenerar siga el mismo patrón visual del sílabo, para tener una experiencia consistente en toda la aplicación.

#### Acceptance Criteria

1. THE Aurora16 SHALL render the regenerate button using the same button_classes helper with variant secondary and size sm
2. THE Aurora16 SHALL display the same refresh icon (circular arrows) as used in Syllabus regenerate button
3. THE Aurora16 SHALL use the same text label pattern as Syllabus ("Regenerar" visible on sm+ screens)
4. THE Aurora16 SHALL apply the same hover and disabled states as Syllabus regenerate button

### Requirement INT-023-3

**User Story:** Como docente, quiero que al hacer clic en regenerar se me pida confirmación, para evitar regenerar accidentalmente el contenido de la sesión.

#### Acceptance Criteria

1. WHEN a Teacher clicks the regenerate button, THE Aurora16 SHALL display a confirmation dialog before proceeding
2. THE Aurora16 SHALL use the same turbo_confirm pattern as implemented in Syllabus regenerate
3. THE Aurora16 SHALL display a confirmation message asking if the Teacher wants to regenerate the Learning Session
4. WHEN a Teacher confirms the action, THE Aurora16 SHALL proceed with regeneration

### Requirement INT-023-4

**User Story:** Como docente, quiero que la regeneración reinicie todas las secciones de la sesión de aprendizaje, para obtener contenido completamente nuevo generado por IA.

#### Acceptance Criteria

1. WHEN regeneration is triggered, THE Aurora16 SHALL update the Learning Session status to generating
2. WHEN regeneration is triggered, THE Aurora16 SHALL reset all Learning Session Sections to pending status
3. WHEN regeneration is triggered, THE Aurora16 SHALL clear the content field of all Learning Session Sections
4. WHEN regeneration is triggered, THE Aurora16 SHALL clear the generated_at timestamp of all Learning Session Sections
5. WHEN regeneration is triggered, THE Aurora16 SHALL clear any error_message from all Learning Session Sections

### Requirement INT-023-5

**User Story:** Como docente, quiero que la regeneración se ejecute en background, para poder continuar usando la aplicación mientras se genera el contenido.

#### Acceptance Criteria

1. WHEN regeneration is triggered, THE Aurora16 SHALL enqueue a LearningSessionGenerationJob with the Learning Session ID
2. THE Aurora16 SHALL redirect the Teacher to the Learning Session show page after enqueuing the job
3. THE Aurora16 SHALL display the generation status banner while the job is running
4. WHEN the job completes, THE Aurora16 SHALL update the Learning Session status via Turbo Streams

### Requirement INT-023-6

**User Story:** Como docente, quiero que el botón de regenerar se deshabilite cuando una sección individual está regenerándose, para evitar conflictos en la generación.

#### Acceptance Criteria

1. WHEN any Learning Session Section has status generating, THE Aurora16 SHALL disable the regenerate button
2. WHEN the regenerate button is disabled, THE Aurora16 SHALL apply opacity-50 and cursor-not-allowed classes
3. WHEN the regenerate button is disabled, THE Aurora16 SHALL NOT display the confirmation dialog on click
4. WHEN all sections complete regeneration, THE Aurora16 SHALL re-enable the regenerate button

### Requirement INT-023-7

**User Story:** Como docente, quiero que la regeneración funcione de forma transaccional, para asegurar que todos los cambios se apliquen correctamente o ninguno.

#### Acceptance Criteria

1. THE Aurora16 SHALL execute all status updates and content clearing within a database transaction
2. IF any update fails during regeneration, THE Aurora16 SHALL rollback all changes
3. WHEN the transaction completes successfully, THE Aurora16 SHALL enqueue the background job
4. IF the transaction fails, THE Aurora16 SHALL display an error message to the Teacher
