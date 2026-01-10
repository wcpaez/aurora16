# Requirements Document

## Introduction

Este documento define los requisitos para la funcionalidad de generación de sílabos con IA en Aurora16. Los profesores podrán generar sílabos completos para sus cursos asignados, utilizando datos existentes del sistema combinados con generación de contenido mediante LLM (RubyLLM). El sílabo incluye 8 secciones principales, con una programación de 18 semanas (16 regulares + 2 de recuperación).

## Glossary

- **Syllabus**: Documento académico que describe el plan de un curso, incluyendo información general, competencias, programación semanal y metodología de evaluación.
- **Teaching_Assignment**: Asignación de un docente a una oferta de curso específica.
- **Course_Offering**: Instancia de una unidad didáctica ofrecida en un período académico.
- **Didactic_Unit**: Unidad didáctica (curso) dentro de un plan curricular.
- **Modular_Certification**: Certificación modular que agrupa unidades didácticas.
- **Curriculum_Plan**: Plan curricular vigente de un programa académico.
- **Academic_Program**: Programa de estudios (carrera técnica).
- **LLM**: Large Language Model, modelo de lenguaje para generación de contenido.
- **RubyLLM**: Gem de Ruby para integración con modelos de lenguaje.
- **Turbo Streams**: Mecanismo de Rails/Hotwire para actualizaciones en tiempo real via WebSocket sin necesidad de canales custom.
- **Syllabus_Section**: Sección individual del sílabo (sumilla, metodología, etc.).
- **Weekly_Schedule**: Programación semanal del curso (18 semanas total).

## Requirements

### Requirement 1: Acceso a generación de sílabo

**User Story:** As a teacher, I want to access the syllabus generation feature from my course page, so that I can create a complete syllabus for my assigned course.

#### Acceptance Criteria

1. WHEN the teacher navigates to a course detail page, THE Syllabus_Generator SHALL display a "Generar Sílabo" button if no syllabus exists for that course.
2. WHEN a syllabus already exists for the course, THE Syllabus_Generator SHALL display the existing syllabus with an option to regenerate.
3. THE Syllabus_Generator SHALL only be accessible to users with an active Teaching_Assignment for the Course_Offering.

### Requirement 2: Modal de inicio de generación

**User Story:** As a teacher, I want to provide minimal input to start syllabus generation, so that I can quickly begin the process without filling extensive forms.

#### Acceptance Criteria

1. WHEN the teacher clicks "Comenzar a generar", THE Syllabus_Generator SHALL display a modal with exactly two input fields: start date (required) and academic approach description (optional).
2. THE Syllabus_Generator SHALL pre-populate the start date field with the Academic_Period start date.
3. THE Syllabus_Generator SHALL allow the academic approach description field to be optional, with a maximum of 2000 characters when provided.
4. WHEN the teacher submits the modal form, THE Syllabus_Generator SHALL close the modal and begin the generation process.

### Requirement 3: Estructura del sílabo

**User Story:** As a teacher, I want the syllabus to follow a standard academic structure, so that it meets institutional requirements.

#### Acceptance Criteria

1. THE Syllabus_Generator SHALL create a syllabus with 8 sections: Información General, Sumilla, Unidad de Competencia, Capacidades e Indicadores, Programación Semanal, Metodología, Ambientes y Recursos, and Evaluación.
2. THE Syllabus_Generator SHALL store each section independently to allow individual updates.
3. THE Syllabus_Generator SHALL maintain the section order as defined in the structure.

### Requirement 4: Información General (Sección I)

**User Story:** As a teacher, I want the general information section to be auto-populated from system data, so that I don't have to enter redundant information.

#### Acceptance Criteria

1. THE Syllabus_Generator SHALL populate Información General with: course name, code, credits, hours (theoretical/practical), semester, modality, Academic_Program name, Curriculum_Plan name, Modular_Certification name, and Academic_Period dates.
2. THE Syllabus_Generator SHALL retrieve all data from existing relationships: Teaching_Assignment → Course_Offering → Didactic_Unit → Modular_Certification → Curriculum_Plan → Academic_Program.
3. THE Syllabus_Generator SHALL complete this section without LLM assistance within 1 second.

### Requirement 5: Generación con LLM y streaming

**User Story:** As a teacher, I want to see the syllabus being generated in real-time, so that I don't have to wait with a loading screen.

#### Acceptance Criteria

1. WHEN generation starts, THE Syllabus_Generator SHALL immediately display the complete syllabus structure with placeholder content for sections pending generation.
2. THE Syllabus_Generator SHALL use Turbo Streams to broadcast updates to the browser as each section is generated.
3. THE Syllabus_Generator SHALL display status indicators for each section: "Pendiente", "Generando...", "Completado".
4. THE Syllabus_Generator SHALL show contextual messages during generation: "Analizando currícula", "Completando sumilla", "Generando programación semanal", "Definiendo metodología de evaluación".
5. IF the LLM service fails during generation, THEN THE Syllabus_Generator SHALL mark the affected section as "Error" and allow retry.

### Requirement 6: Sumilla (Sección II)

**User Story:** As a teacher, I want the course summary to be generated based on curriculum data, so that it accurately reflects the course objectives.

#### Acceptance Criteria

1. THE Syllabus_Generator SHALL generate the Sumilla using LLM with context from: Didactic_Unit name, capacity_description, indicators, Modular_Certification competencies, and the teacher's academic approach.
2. THE Syllabus_Generator SHALL limit the Sumilla to 150-250 words.
3. THE Syllabus_Generator SHALL write the Sumilla in formal academic Spanish.

### Requirement 7: Unidad de Competencia (Sección III)

**User Story:** As a teacher, I want the competency unit section to reflect the module's learning outcomes, so that students understand what they will achieve.

#### Acceptance Criteria

1. THE Syllabus_Generator SHALL generate the Unidad de Competencia using LLM with context from: Modular_Certification name and competencies, and Didactic_Unit capacity_description.
2. THE Syllabus_Generator SHALL format the output as a clear competency statement.

### Requirement 8: Capacidades e Indicadores (Sección IV)

**User Story:** As a teacher, I want the capabilities and indicators section to be derived from curriculum data, so that it aligns with the official curriculum.

#### Acceptance Criteria

1. THE Syllabus_Generator SHALL populate Capacidades e Indicadores primarily from Didactic_Unit.indicators and capacity_description.
2. THE Syllabus_Generator SHALL use LLM to improve formatting and clarity of existing indicators.
3. THE Syllabus_Generator SHALL distinguish between technical capacities (capacity_type: technical) and employability capacities (capacity_type: employability).

### Requirement 9: Programación Semanal (Sección V)

**User Story:** As a teacher, I want a complete 18-week schedule generated automatically, so that I have a structured plan for the entire course.

#### Acceptance Criteria

1. THE Syllabus_Generator SHALL generate a schedule with 18 weeks: 16 regular weeks plus Week 17 (recovery process) and Week 18 (recovery evaluation).
2. WHEN generating the schedule, THE Syllabus_Generator SHALL calculate date ranges for each week starting from the user-provided start date.
3. THE Syllabus_Generator SHALL generate for each week: week number, date range, capacity indicator, learning session title, content description, session achievement indicators, and evaluation instrument.
4. THE Syllabus_Generator SHALL distribute Didactic_Unit.indicators across the 16 regular weeks proportionally.
5. THE Syllabus_Generator SHALL use LLM to generate learning sessions, content, and session indicators based on the distributed capacity indicators.
6. THE Syllabus_Generator SHALL store the weekly schedule in a structured format (JSONB or dedicated table) to support future functionality mapping.

### Requirement 10: Metodología (Sección VI)

**User Story:** As a teacher, I want the methodology section to suggest appropriate teaching methods, so that I have guidance on instructional approaches.

#### Acceptance Criteria

1. THE Syllabus_Generator SHALL generate Metodología using LLM with context from: capacity_type (technical vs employability), total_hours distribution, and the teacher's academic approach.
2. THE Syllabus_Generator SHALL include both theoretical and practical methodology recommendations.

### Requirement 11: Ambientes y Recursos (Sección VII)

**User Story:** As a teacher, I want suggested learning environments and resources, so that I can prepare the necessary materials.

#### Acceptance Criteria

1. THE Syllabus_Generator SHALL generate Ambientes y Recursos using LLM based on: Didactic_Unit content, capacity_type, and Course_Offering modality.
2. THE Syllabus_Generator SHALL categorize resources into: physical spaces, equipment, software, and bibliographic materials.

### Requirement 12: Evaluación (Sección VIII)

**User Story:** As a teacher, I want an evaluation strategy that aligns with the weekly schedule, so that assessment is integrated with learning activities.

#### Acceptance Criteria

1. THE Syllabus_Generator SHALL generate Evaluación using LLM with context from: the generated weekly schedule evaluation instruments, capacity indicators, and institutional evaluation guidelines.
2. THE Syllabus_Generator SHALL include evaluation criteria, weights, and timing aligned with the 18-week schedule.

### Requirement 13: Persistencia del sílabo

**User Story:** As a teacher, I want my generated syllabus to be saved automatically, so that I can access it later without regenerating.

#### Acceptance Criteria

1. THE Syllabus_Generator SHALL automatically save each section as it is generated.
2. THE Syllabus_Generator SHALL associate the syllabus with the specific Teaching_Assignment.
3. THE Syllabus_Generator SHALL store generation metadata: created_at, generation_duration, LLM model used, and user inputs.
4. THE Syllabus_Generator SHALL allow only one syllabus per Teaching_Assignment (regeneration replaces existing).

### Requirement 14: Visualización del sílabo

**User Story:** As a teacher, I want to view my completed syllabus in a readable format, so that I can review and share it.

#### Acceptance Criteria

1. WHEN the syllabus is complete, THE Syllabus_Generator SHALL display all sections in a formatted, printable view.
2. THE Syllabus_Generator SHALL display the weekly schedule as a responsive table with all columns visible.
3. THE Syllabus_Generator SHALL provide a print-friendly CSS layout for physical copies.

### Requirement 15: Edición de secciones

**User Story:** As a teacher, I want to edit individual sections after generation, so that I can customize the content to my needs.

#### Acceptance Criteria

1. THE Syllabus_Generator SHALL allow inline editing of any section content.
2. WHEN a section is edited, THE Syllabus_Generator SHALL save changes without affecting other sections.
3. THE Syllabus_Generator SHALL track whether a section was manually edited (edited_at timestamp).
