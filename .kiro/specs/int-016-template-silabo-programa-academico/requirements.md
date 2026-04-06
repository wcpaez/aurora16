# Requirements Document

## Introduction

Este documento define los requisitos para permitir que los coordinadores puedan subir y administrar templates de sílabo específicos para sus programas académicos. Actualmente, solo existe la capacidad de subir templates a nivel de organización, lo que limita la personalización cuando diferentes programas académicos requieren formatos distintos.

La solución implementará un sistema de prioridad donde el template del programa académico se usará primero, y si no existe, se utilizará el template de la organización como fallback.

## Glossary

- **Aurora16**: Sistema de gestión curricular y planificación académica
- **Coordinator**: Usuario con rol de coordinador asignado a un programa académico específico
- **Academic Program**: Programa de estudios (carrera técnica) dentro de una organización
- **Organization**: Institución educativa que contiene múltiples programas académicos
- **Syllabus Template**: Archivo .docx que define el formato y estructura del documento de sílabo
- **Syllabus Document**: Documento Word generado a partir del template y los datos del sílabo
- **Active Storage**: Sistema de Rails para gestión de archivos adjuntos
- **Template Resolution**: Proceso de determinar qué template usar para generar el documento

## Requirements

### Requirement INT-016-1

**User Story:** Como coordinador, quiero subir un template de sílabo para mi programa académico, para que los cursos de mi programa usen un formato específico.

#### Acceptance Criteria

1. WHEN a Coordinator accesses the Academic Program edit page, THE Aurora16 SHALL display a file upload field for the syllabus template
2. WHEN a Coordinator uploads a syllabus template file, THE Aurora16 SHALL validate that the file is a .docx document
3. WHEN a Coordinator uploads a syllabus template file, THE Aurora16 SHALL validate that the file size is less than 10MB
4. WHEN a Coordinator successfully uploads a syllabus template, THE Aurora16 SHALL associate the template with the Academic Program
5. WHEN a Coordinator uploads a new syllabus template, THE Aurora16 SHALL replace the existing template for that Academic Program

### Requirement INT-016-2

**User Story:** Como coordinador, quiero ver el template actual de mi programa académico, para saber si ya existe uno configurado.

#### Acceptance Criteria

1. WHEN a Coordinator accesses the Academic Program edit page, THE Aurora16 SHALL display the current syllabus template filename if one exists
2. WHEN a Coordinator accesses the Academic Program edit page with no template, THE Aurora16 SHALL display a message indicating no template is configured
3. WHEN a Coordinator views an Academic Program with a template, THE Aurora16 SHALL provide an option to remove the current template
4. WHEN a Coordinator removes a syllabus template, THE Aurora16 SHALL detach the template from the Academic Program

### Requirement INT-016-3

**User Story:** Como sistema, quiero aplicar una regla de prioridad al generar documentos de sílabo, para usar el template más específico disponible.

#### Acceptance Criteria

1. WHEN the Aurora16 generates a Syllabus Document, THE Aurora16 SHALL check if the Academic Program has an attached syllabus template
2. IF the Academic Program has a syllabus template attached, THEN THE Aurora16 SHALL use the Academic Program template for document generation
3. IF the Academic Program does not have a syllabus template attached, THEN THE Aurora16 SHALL use the Organization template for document generation
4. IF neither the Academic Program nor the Organization has a syllabus template, THEN THE Aurora16 SHALL log an error and notify the user that no template is available
5. WHEN the Aurora16 resolves the template, THE Aurora16 SHALL log which template source was used for audit purposes

### Requirement INT-016-4

**User Story:** Como administrador del sistema, quiero que solo usuarios autorizados puedan gestionar templates de programa académico, para mantener la seguridad y control de acceso.

#### Acceptance Criteria

1. WHEN a User without coordinator role attempts to upload a syllabus template to an Academic Program, THE Aurora16 SHALL deny the action
2. WHEN a Coordinator attempts to upload a syllabus template to an Academic Program they do not coordinate, THE Aurora16 SHALL deny the action
3. WHEN a Coordinator with proper authorization uploads a syllabus template, THE Aurora16 SHALL allow the action
4. WHEN an Admin user accesses an Academic Program, THE Aurora16 SHALL allow template management regardless of coordinator assignment

### Requirement INT-016-5

**User Story:** Como desarrollador, quiero que el modelo Academic Program soporte Active Storage para templates, para mantener consistencia con el modelo Organization.

#### Acceptance Criteria

1. THE Aurora16 SHALL add Active Storage attachment capability to the Academic Program model for syllabus templates
2. THE Aurora16 SHALL validate syllabus template content type as .docx format
3. THE Aurora16 SHALL validate syllabus template file size to be less than 10MB
4. THE Aurora16 SHALL provide validation error messages in Spanish
5. THE Aurora16 SHALL handle template attachment and detachment operations safely

### Requirement INT-016-6

**User Story:** Como coordinador, quiero que la interfaz de gestión de templates sea clara y fácil de usar, para poder administrar el template sin confusión.

#### Acceptance Criteria

1. THE Aurora16 SHALL display the template upload field in a clearly labeled section
2. THE Aurora16 SHALL show visual feedback when a template is being uploaded
3. WHEN a template upload fails, THE Aurora16 SHALL display a clear error message explaining the reason
4. WHEN a template upload succeeds, THE Aurora16 SHALL display a success message
5. THE Aurora16 SHALL provide help text explaining the template requirements and priority rules
