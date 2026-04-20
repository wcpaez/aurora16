# Requirements Document

## Introduction

Este documento define los requisitos para implementar la funcionalidad de aprobación de sesiones de aprendizaje en Aurora16, replicando el patrón existente en sílabos. La funcionalidad permitirá a los docentes finalizar y aprobar sesiones de aprendizaje, bloqueando su edición posterior y generando automáticamente un documento Word con el contenido aprobado.

## Glossary

- **Learning Session**: Sesión de aprendizaje asociada a una semana específica del sílabo, contiene 4 secciones (información general, secuencia didáctica, actividades de evaluación, lista de cotejo)
- **Syllabus**: Sílabo del curso que contiene el cronograma semanal y las sesiones de aprendizaje
- **Review Status**: Estado de revisión que indica si el contenido está en borrador (draft) o finalizado (finalized)
- **Teaching Assignment**: Asignación docente que representa un curso activo
- **Finalize Action**: Acción de aprobar y marcar como finalizado el contenido
- **Generated Document**: Documento Word generado automáticamente con el contenido de la sesión
- **Editable State**: Estado que permite modificar el contenido (solo en draft y curso activo)
- **Background Job**: Trabajo asíncrono ejecutado en segundo plano para tareas de larga duración
- **Organization**: Institución educativa que puede tener plantillas de documentos
- **Academic Program**: Programa académico que puede tener plantillas de documentos específicas

## Requirements

### Requirement INT-024-1

**User Story:** Como docente, quiero aprobar una sesión de aprendizaje completada, para marcarla como finalizada y evitar modificaciones posteriores.

#### Acceptance Criteria

1. WHEN THE Docente clicks the finalize button, THE Aurora16 SHALL verify that the Learning Session status is completed
2. WHEN THE Docente clicks the finalize button, THE Aurora16 SHALL verify that the Learning Session review_status is draft
3. IF the Learning Session meets finalization criteria, THEN THE Aurora16 SHALL update the review_status to finalized
4. WHEN THE Learning Session is finalized, THE Aurora16 SHALL prevent further edits to the Learning Session
5. WHEN THE Learning Session is finalized, THE Aurora16 SHALL prevent regeneration of the entire Learning Session
6. WHEN THE Learning Session is finalized, THE Aurora16 SHALL prevent regeneration of individual sections

### Requirement INT-024-2

**User Story:** Como docente, quiero que se genere automáticamente un documento Word al aprobar la sesión de aprendizaje, para tener una versión descargable del contenido aprobado.

#### Acceptance Criteria

1. WHEN THE Learning Session is finalized, THE Aurora16 SHALL enqueue a Background Job to generate the Word document
2. THE Aurora16 SHALL verify that an Organization or Academic Program template exists before generating the document
3. WHEN THE Background Job executes, THE Aurora16 SHALL serialize the Learning Session data to JSON format
4. WHEN THE Background Job executes, THE Aurora16 SHALL invoke the Python script with the template and data files
5. IF the document generation succeeds, THEN THE Aurora16 SHALL attach the generated document to the Learning Session
6. IF the document generation fails, THEN THE Aurora16 SHALL log the error and notify the Docente via toast message

### Requirement INT-024-3

**User Story:** Como docente, quiero descargar el documento Word generado de la sesión de aprendizaje aprobada, para compartirlo o imprimirlo.

#### Acceptance Criteria

1. WHEN THE Generated Document is attached, THE Aurora16 SHALL display a download button in the Learning Session view
2. WHEN THE Docente clicks the download button, THE Aurora16 SHALL serve the Generated Document as an attachment
3. THE Aurora16 SHALL name the Generated Document with the pattern "sesion_aprendizaje_{didactic_unit_code}_{section_code}_semana_{week_number}.docx"
4. IF no Generated Document exists, THEN THE Aurora16 SHALL hide the download button

### Requirement INT-024-4

**User Story:** Como docente, quiero que el botón de aprobar solo esté disponible cuando la sesión esté completamente generada, para evitar aprobar contenido incompleto.

#### Acceptance Criteria

1. WHILE the Learning Session status is pending or generating, THE Aurora16 SHALL hide the finalize button
2. WHILE the Learning Session status is failed, THE Aurora16 SHALL hide the finalize button
3. WHILE the Learning Session review_status is finalized, THE Aurora16 SHALL hide the finalize button
4. WHEN the Learning Session status is completed AND review_status is draft, THE Aurora16 SHALL display the finalize button
5. WHILE the Teaching Assignment is not active, THE Aurora16 SHALL hide the finalize button

### Requirement INT-024-5

**User Story:** Como sistema, quiero validar que existe una plantilla antes de permitir la aprobación, para evitar errores en la generación del documento.

#### Acceptance Criteria

1. WHEN THE Docente attempts to finalize, THE Aurora16 SHALL verify that the Organization has a syllabus_template attached OR the Academic Program has a syllabus_template attached
2. IF no template exists, THEN THE Aurora16 SHALL display an error message to the Docente
3. IF no template exists, THEN THE Aurora16 SHALL prevent the finalization action
4. THE Aurora16 SHALL prioritize the Academic Program template over the Organization template when both exist

### Requirement INT-024-6

**User Story:** Como docente, quiero recibir notificaciones sobre el progreso de la generación del documento, para saber cuándo está listo para descargar.

#### Acceptance Criteria

1. WHEN THE finalization succeeds, THE Aurora16 SHALL display a success toast message to the Docente
2. WHEN THE document generation job starts, THE Aurora16 SHALL broadcast a toast message indicating generation in progress
3. WHEN THE document generation succeeds, THE Aurora16 SHALL broadcast a toast message with success notification
4. WHEN THE document generation succeeds, THE Aurora16 SHALL update the UI to show the download button via Turbo Stream
5. IF the document generation fails, THEN THE Aurora16 SHALL broadcast an error toast message to the Docente

### Requirement INT-024-7

**User Story:** Como sistema, quiero serializar correctamente los datos de la sesión de aprendizaje, para que el documento Word contenga toda la información necesaria.

#### Acceptance Criteria

1. THE Aurora16 SHALL include organization name in the serialized data
2. THE Aurora16 SHALL include academic program name in the serialized data
3. THE Aurora16 SHALL include didactic unit information (name, code, credits, hours) in the serialized data
4. THE Aurora16 SHALL include course offering information (section code, modality) in the serialized data
5. THE Aurora16 SHALL include instructor information (name, email, shift) in the serialized data
6. THE Aurora16 SHALL include week information (week number, dates) in the serialized data
7. THE Aurora16 SHALL include all four Learning Session sections with their content in the serialized data
8. THE Aurora16 SHALL format dates using Spanish locale (I18n.l) in the serialized data

### Requirement INT-024-8

**User Story:** Como desarrollador, quiero que el código de aprobación de sesión de aprendizaje siga el mismo patrón que sílabos, para mantener consistencia en la arquitectura.

#### Acceptance Criteria

1. THE Aurora16 SHALL implement a finalize action in the LearningSessionsController following the same pattern as SyllabusController
2. THE Aurora16 SHALL implement a finalize! method in the LearningSession model following the same pattern as Syllabus model
3. THE Aurora16 SHALL implement a to_document_data method in the LearningSession model to serialize data
4. THE Aurora16 SHALL create a GenerateLearningSessionDocumentJob following the same pattern as GenerateSyllabusDocumentJob
5. THE Aurora16 SHALL use the same template resolution logic (Academic Program → Organization) as syllabus document generation
6. THE Aurora16 SHALL implement a download_document action in the LearningSessionsController following the same pattern as SyllabusController
