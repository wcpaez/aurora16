# Requirements Document

## Introduction

Este documento especifica los requisitos para implementar la generación real de documentos Word de sílabos en Aurora16. Actualmente, el sistema tiene la infraestructura básica (botón de aprobación, job, script Python) pero genera documentos dummy sin datos reales. Esta funcionalidad permitirá generar documentos Word profesionales con toda la información del sílabo usando un template parametrizable con la librería docxtpl.

## Glossary

- **Aurora16**: Sistema de gestión curricular y planificación académica
- **Syllabus**: Sílabo o plan de estudios de una unidad didáctica
- **Teaching Assignment**: Asignación de un docente a una oferta de curso
- **Syllabus Section**: Sección del sílabo (10 tipos: información general, sumilla, competencias, etc.)
- **Syllabus Week**: Semana del cronograma del sílabo (hasta 18 semanas)
- **Template**: Archivo Word (.docx) con marcadores de variables para ser reemplazados con datos reales
- **docxtpl**: Librería Python para generar documentos Word desde templates con sintaxis Jinja2
- **GenerateSyllabusDocumentJob**: Job de Rails que ejecuta el script Python de generación
- **Organization**: Institución educativa que posee el template de sílabo
- **Didactic Unit**: Unidad didáctica o curso con créditos, horas e indicadores

## Requirements

### Requirement INT-015-1

**User Story:** Como docente, quiero que el documento Word generado contenga todos los datos de mi sílabo, para tener un documento profesional completo y preciso.

#### Acceptance Criteria

1. WHEN THE Aurora16 finalizes a Syllabus, THE Aurora16 SHALL serialize all Syllabus data using the to_document_data method
2. THE Aurora16 SHALL include organization name, academic program name, curriculum plan name, and modular certification name in the serialized data
3. THE Aurora16 SHALL include didactic unit information with name, code, theoretical credits, practical credits, total credits, theoretical hours, practical hours, and total hours
4. THE Aurora16 SHALL include course offering details with section code, full code, modality, and capacity
5. THE Aurora16 SHALL include instructor information with formal name, work email, and shift
6. THE Aurora16 SHALL include syllabus metadata with start date, academic period name, and academic approach
7. THE Aurora16 SHALL serialize all Syllabus Sections with type, type label, content, and position
8. THE Aurora16 SHALL serialize all Syllabus Weeks with week number, week type, dates, capacity indicator, learning session, content description, session indicators, and evaluation instrument

### Requirement INT-015-2

**User Story:** Como administrador del sistema, quiero definir un template Word con variables dinámicas, para controlar el formato y estructura del documento generado.

#### Acceptance Criteria

1. THE Aurora16 SHALL support Word templates with Jinja2 syntax for variable substitution
2. THE Aurora16 SHALL define simple variables using double curly braces syntax (e.g., {{organization_name}})
3. THE Aurora16 SHALL define iterable blocks using Jinja2 for loops for sections and weeks arrays
4. THE Aurora16 SHALL provide a template structure that matches the visual layout of the syllabus show view
5. THE Aurora16 SHALL handle missing or empty values in the template without breaking document generation
6. THE Aurora16 SHALL store the template as an Active Storage attachment on the Organization model

### Requirement INT-015-3

**User Story:** Como desarrollador, quiero que el script Python procese correctamente el template y los datos, para generar documentos Word válidos y completos.

#### Acceptance Criteria

1. THE Aurora16 SHALL use the docxtpl library to render Word templates with JSON data
2. WHEN THE GenerateSyllabusDocumentJob executes, THE Aurora16 SHALL download the Organization template to a temporary file
3. THE Aurora16 SHALL write the serialized Syllabus data to a temporary JSON file
4. THE Aurora16 SHALL invoke the Python script with template path, data path, and output path as arguments
5. WHEN THE Python script completes successfully, THE Aurora16 SHALL attach the generated document to the Syllabus
6. IF THE Python script fails, THEN THE Aurora16 SHALL log the error and broadcast a failure notification to the user
7. THE Aurora16 SHALL clean up all temporary files after document generation completes or fails

### Requirement INT-015-4

**User Story:** Como docente, quiero que el documento generado refleje la estructura visual del sílabo en pantalla, para mantener consistencia entre la vista web y el documento descargable.

#### Acceptance Criteria

1. THE Aurora16 SHALL organize template sections in the same order as displayed in the syllabus show view
2. THE Aurora16 SHALL render the general information section with fixed database fields
3. THE Aurora16 SHALL render all LLM-generated sections with their content
4. THE Aurora16 SHALL render the capabilities section as a two-column table matching the database structure
5. THE Aurora16 SHALL render the weekly schedule as a table with all weeks in chronological order
6. THE Aurora16 SHALL include section type labels in Spanish matching the i18n translations
7. THE Aurora16 SHALL format dates using the long format matching the Spanish locale

### Requirement INT-015-5

**User Story:** Como administrador del sistema, quiero documentación clara del contrato de datos del template, para poder crear y mantener templates personalizados por organización.

#### Acceptance Criteria

1. THE Aurora16 SHALL provide documentation listing all available template variables
2. THE Aurora16 SHALL document the structure of the sections array with all available fields
3. THE Aurora16 SHALL document the structure of the weeks array with all available fields
4. THE Aurora16 SHALL provide examples of Jinja2 syntax for iterating over sections and weeks
5. THE Aurora16 SHALL document how to handle optional fields that may be null or empty
6. THE Aurora16 SHALL provide a sample template file as reference for organizations
