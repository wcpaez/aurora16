# Requirements Document

## Introduction

Este documento define los requisitos para implementar la sección "I. INFORMACIÓN GENERAL" en la vista de sesión de aprendizaje de Aurora16. El objetivo es mostrar una tabla estructurada con información contextual de la sesión, replicando el estilo visual y la estructura de datos utilizada en el sílabo, pero adaptada al contexto específico de una sesión de aprendizaje individual.

La sesión de aprendizaje corresponde a una semana específica (`SyllabusWeek`) del sílabo generado. Por lo tanto, todos los datos se obtienen a través de la cadena de relaciones: `SyllabusWeek` → `Syllabus` → `TeachingAssignment` → `CourseOffering` → `DidacticUnit` / `AcademicPeriod` / `Organization`.

La sección debe obtener todos los datos desde estas relaciones existentes en la base de datos, sin valores hardcodeados, y presentarlos en un formato consistente con el Design System Aurora16 (Neo-Academia Institucional).

## Glossary

- **Aurora16**: Sistema de gestión curricular y planificación académica
- **Learning Session**: Vista de detalle de una sesión de aprendizaje correspondiente a una semana del sílabo
- **Syllabus Week**: Semana del cronograma del sílabo (1-18 semanas) - modelo `SyllabusWeek`
- **Syllabus**: Sílabo generado para un curso - modelo `Syllabus`
- **Teaching Assignment**: Asignación de un docente a una oferta de curso (referido como "course" en el código) - modelo `TeachingAssignment`
- **Course Offering**: Oferta de curso en un período académico - modelo `CourseOffering`
- **Didactic Unit**: Unidad didáctica (curso/asignatura) dentro de un plan curricular - modelo `DidacticUnit`
- **Modular Certification**: Módulo formativo que agrupa unidades didácticas - modelo `ModularCertification`
- **Academic Program**: Programa de estudios (carrera técnica) - modelo `AcademicProgram`
- **Academic Period**: Período académico (semestre/ciclo) - modelo `AcademicPeriod`
- **Capacity Indicator**: Indicador de logro de la capacidad de la unidad didáctica (campo `capacity_indicator` en `SyllabusWeek`)
- **Session Indicator**: Indicador de logro específico vinculado a la sesión (campo `session_indicators` en `SyllabusWeek`)
- **Design System**: Sistema de diseño Aurora16 con componentes y tokens de estilo
- **General Info Section**: Sección de información general que muestra datos contextuales
- **Data Chain**: Cadena de relaciones de base de datos: SyllabusWeek → Syllabus → TeachingAssignment → CourseOffering → DidacticUnit/AcademicPeriod

## Requirements

### Requirement INT-019-1

**User Story:** Como docente, quiero ver la información general de la sesión de aprendizaje en una tabla estructurada, para entender el contexto académico completo de la sesión.

#### Acceptance Criteria

1. THE Learning Session Detail View SHALL display a section titled "I. INFORMACIÓN GENERAL"
2. THE Aurora16 SHALL present the General Info Section using a table structure with two columns: label and value
3. THE Aurora16 SHALL apply the same visual styling used in the Syllabus General Info Section
4. THE Aurora16 SHALL position the General Info Section as the first section in the Learning Session Detail View
5. THE Aurora16 SHALL use Design System table components with border-neutral-200 borders and rounded-lg corners

### Requirement INT-019-2

**User Story:** Como docente, quiero ver los datos del programa académico y módulo formativo en la información general, para identificar el contexto curricular de la sesión.

#### Acceptance Criteria

1. THE Aurora16 SHALL display the Academic Program name obtained through the Data Chain: week.syllabus.teaching_assignment.didactic_unit.curriculum_plan.academic_program.name
2. THE Aurora16 SHALL display the Modular Certification name obtained through: week.syllabus.teaching_assignment.didactic_unit.modular_certification.name
3. WHERE THE Modular Certification has competencies defined, THE Aurora16 SHALL display the module competency text from modular_certification.competencies
4. WHERE THE Academic Program has employability_competencies defined, THE Aurora16 SHALL display the first employability competency from the JSONB array
5. THE Aurora16 SHALL retrieve all data through the Data Chain without hardcoded values

### Requirement INT-019-3

**User Story:** Como docente, quiero ver los datos de la unidad didáctica y período académico en la información general, para identificar el curso y ciclo específico.

#### Acceptance Criteria

1. THE Aurora16 SHALL display the Didactic Unit name from week.syllabus.teaching_assignment.didactic_unit.name
2. THE Aurora16 SHALL display the Academic Period code from week.syllabus.teaching_assignment.academic_period.code
3. THE Aurora16 SHALL display the semester number in Roman numerals (I, II, III, IV, V, VI) from didactic_unit.recommended_semester
4. WHERE THE Didactic Unit has capacity_description defined, THE Aurora16 SHALL display the capacity text from didactic_unit.capacity_description
5. THE Aurora16 SHALL handle null or missing values by displaying a dash "-" character

### Requirement INT-019-4

**User Story:** Como docente, quiero ver los indicadores de logro relevantes en la información general, para entender los objetivos de aprendizaje de la sesión.

#### Acceptance Criteria

1. WHERE THE Didactic Unit has indicators defined in the JSONB array, THE Aurora16 SHALL display the first indicator description from didactic_unit.indicators
2. WHERE THE Syllabus Week has capacity_indicator defined, THE Aurora16 SHALL display the capacity indicator text from week.capacity_indicator
3. WHERE THE Syllabus Week has session_indicators defined, THE Aurora16 SHALL display the session-specific indicators from week.session_indicators
4. THE Aurora16 SHALL format multiple indicators as a readable text when present
5. THE Aurora16 SHALL display a dash "-" when no indicators are available

### Requirement INT-019-5

**User Story:** Como docente, quiero ver la información específica de la sesión en la información general, para identificar el título, fechas y duración de la sesión.

#### Acceptance Criteria

1. WHERE THE Syllabus Week has learning_session defined, THE Aurora16 SHALL display the session title from week.learning_session
2. THE Aurora16 SHALL display the session development dates using week.start_date and week.end_date
3. THE Aurora16 SHALL format dates using Spanish long format via I18n.l(date, format: :long)
4. THE Aurora16 SHALL display the activity type based on week.week_type enum (regular, recovery_process, recovery_evaluation)
5. THE Aurora16 SHALL calculate pedagogical hours by dividing didactic_unit.total_hours by 16 weeks

### Requirement INT-019-6

**User Story:** Como docente, quiero ver la información del docente responsable en la información general, para identificar quién imparte la sesión.

#### Acceptance Criteria

1. THE Aurora16 SHALL display the teacher name using week.syllabus.teaching_assignment.display_formal_name method
2. THE display_formal_name method SHALL return formal_name if present, otherwise fallback to user.display_name
3. THE Aurora16 SHALL retrieve teacher data through the Data Chain: week.syllabus.teaching_assignment.user
4. THE Aurora16 SHALL display the teacher information in the same format used in the Syllabus General Info Section
5. THE Aurora16 SHALL handle missing teacher data gracefully by displaying available information

### Requirement INT-019-7

**User Story:** Como docente, quiero que la tabla de información general sea responsive y accesible, para poder consultarla desde cualquier dispositivo.

#### Acceptance Criteria

1. THE Aurora16 SHALL apply responsive design classes to the General Info Section table
2. THE Aurora16 SHALL enable horizontal scrolling on mobile devices when table width exceeds viewport
3. THE Aurora16 SHALL use text-xs on mobile and text-sm on desktop for table content
4. THE Aurora16 SHALL maintain a minimum table width of 400px for readability
5. THE Aurora16 SHALL follow WCAG accessibility guidelines for table structure and contrast

### Requirement INT-019-8

**User Story:** Como docente, quiero que la información general se integre visualmente con el resto de la sesión de aprendizaje, para tener una experiencia consistente.

#### Acceptance Criteria

1. THE Aurora16 SHALL use the same section_block partial pattern used for other Learning Session sections
2. THE Aurora16 SHALL apply consistent spacing (space-y-4 sm:space-y-6) between sections
3. THE Aurora16 SHALL use Design System card_classes for the section container
4. THE Aurora16 SHALL maintain visual hierarchy with text-lg font-semibold for section titles
5. THE Aurora16 SHALL apply the same color scheme (neutral-50 for labels, neutral-900 for values) used in the Syllabus

