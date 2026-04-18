# Design Document

## Overview

Este documento define el diseño para implementar la sección "I. INFORMACIÓN GENERAL" en la vista de sesión de aprendizaje de Aurora16. La solución reutiliza el patrón visual y estructural del sílabo, adaptándolo al contexto específico de una sesión de aprendizaje individual.

**Decisiones clave:**
1. **Reutilización de componentes**: Usar el mismo estilo de tabla del sílabo para mantener consistencia visual
2. **Datos desde relaciones**: Obtener todos los datos a través de la cadena `SyllabusWeek` → `Syllabus` → `TeachingAssignment` → `CourseOffering` → `DidacticUnit`
3. **Partial dedicado**: Crear un partial específico `_learning_session_general_info.html.erb` para encapsular la lógica
4. **Campos adaptados**: Incluir campos específicos de la sesión (fechas, tipo de actividad, horas semanales) además de los datos curriculares

La implementación mantiene consistencia con el Design System Aurora16 (Neo-Academia Institucional) y sigue las convenciones de Rails establecidas en el proyecto.

## Architecture

### Data Flow

```
SyllabusWeek (@week)
└── Syllabus (@week.syllabus)
    └── TeachingAssignment (@week.syllabus.teaching_assignment)
        ├── CourseOffering (teaching_assignment.course_offering)
        │   ├── AcademicPeriod (course_offering.academic_period)
        │   └── DidacticUnit (course_offering.didactic_unit)
        │       ├── CurriculumPlan (didactic_unit.curriculum_plan)
        │       │   └── AcademicProgram (curriculum_plan.academic_program)
        │       └── ModularCertification (didactic_unit.modular_certification)
        └── User (teaching_assignment.user)
```

### View Structure

```
app/views/app/learning_sessions/show.html.erb
└── render "app/learning_sessions/section_block" (Section 1)
    └── render "app/learning_sessions/learning_session_general_info"
        └── Table with 15 rows of contextual data
```

### Component Hierarchy

```
Learning Session Detail View
├── Header (breadcrumb, title, status badge)
├── Status Banner (if pending/in_development)
└── Main Content Card
    ├── Section 1: Información General ← NEW IMPLEMENTATION
    │   └── Table with 15 data rows
    ├── Section 2: Secuencia Didáctica (placeholder)
    ├── Section 3: Actividades de Evaluación (placeholder)
    └── Section 4: Lista de Cotejo (placeholder)
```

## Components and Interfaces

### 1. Learning Session General Info Partial

**File**: `app/views/app/learning_sessions/_learning_session_general_info.html.erb`

**Purpose**: Render the general information table for a learning session

**Parameters**:
- `week` (SyllabusWeek): The week object containing all session data

**Visual Structure**:

```
┌─────────────────────────────────────────────────────────┐
│ I. INFORMACIÓN GENERAL                                  │
├─────────────────────────────────────────────────────────┤
│ ┌─────────────────────────────────────────────────────┐ │
│ │ Label Column (40%)    │ Value Column (60%)         │ │
│ ├───────────────────────┼────────────────────────────┤ │
│ │ 1.1. Programa de      │ [Academic Program Name]    │ │
│ │      Estudios         │                            │ │
│ ├───────────────────────┼────────────────────────────┤ │
│ │ 1.2. Módulo formativo │ [Modular Certification]    │ │
│ ├───────────────────────┼────────────────────────────┤ │
│ │ 1.3. Competencia del  │ [Module Competency]        │ │
│ │      módulo           │                            │ │
│ ├───────────────────────┼────────────────────────────┤ │
│ │ ...                   │ ...                        │ │
│ └───────────────────────┴────────────────────────────┘ │
└─────────────────────────────────────────────────────────┘
```

**Table Rows** (15 total):

1. **1.1. Programa de Estudios**: `academic_program.name`
2. **1.2. Módulo formativo**: `modular_certification.name`
3. **1.3. Competencia del módulo**: `modular_certification.competencies` (first 200 chars)
4. **1.4. Competencia para la empleabilidad**: `academic_program.employability_competencies[0]` (first 200 chars)
5. **1.5. Unidad Didáctica**: `didactic_unit.name`
6. **1.6. Periodo Lectivo**: `academic_period.code`
7. **1.7. Periodo Académico**: Semester in Roman numerals (I-VI)
8. **1.8. Capacidad de la unidad didáctica**: `didactic_unit.capacity_description` (first 200 chars)
9. **1.9. Indicador de logro de la capacidad**: `didactic_unit.indicators[0][:description]` (first 200 chars)
10. **1.10. Indicador de logro vinculado a la sesión**: `week.session_indicators` (first 200 chars)
11. **1.11. Sesión de aprendizaje**: `week.learning_session`
12. **1.12. Fechas de desarrollo**: `week.start_date` - `week.end_date` (formatted)
13. **1.13. Tipo de actividad**: `week.week_type` (translated)
14. **1.14. Horas de dedicación pedagógica**: Calculated from `didactic_unit.total_hours / 16`
15. **1.15. Docente responsable**: `teaching_assignment.display_formal_name`

### 2. Integration with Section Block

**Current Implementation** (in `show.html.erb`):

```erb
<%# Section 1: Información General %>
<%= render "app/learning_sessions/section_block",
  title: "Información General",
  section_number: 1,
  content: @learning_session_status == :approved ? "<p>...</p>" : nil,
  status: @learning_session_status %>
```

**New Implementation**:

```erb
<%# Section 1: Información General %>
<%= render "app/learning_sessions/section_block",
  title: "Información General",
  section_number: 1,
  content: render("app/learning_sessions/learning_session_general_info", week: @week),
  status: :approved %>  <%# Always show, not dependent on session status %>
```

**Rationale**: The general information is always available (it comes from database relationships), so it should always be displayed regardless of the learning session status.

### 3. Data Extraction Logic

**Helper Variables** (defined at the top of the partial):

```ruby
<%
  # Extract all related data through the relationship chain
  syllabus = week.syllabus
  teaching_assignment = syllabus.teaching_assignment
  course_offering = teaching_assignment.course_offering
  didactic_unit = course_offering.didactic_unit
  modular_certification = didactic_unit.modular_certification
  curriculum_plan = didactic_unit.curriculum_plan
  academic_program = curriculum_plan.academic_program
  academic_period = course_offering.academic_period
  user = teaching_assignment.user

  # Calculate semester in Roman numerals
  semester_roman = case didactic_unit.recommended_semester
    when 1 then "I"
    when 2 then "II"
    when 3 then "III"
    when 4 then "IV"
    when 5 then "V"
    when 6 then "VI"
    else didactic_unit.recommended_semester&.to_s || "-"
  end

  # Calculate weekly pedagogical hours
  total_hours_semester = didactic_unit.total_hours || 0
  weekly_hours = (total_hours_semester / 16.0).round(1)

  # Format dates
  date_range = "#{l(week.start_date, format: :long)} – #{l(week.end_date, format: :long)}"

  # Get activity type (Spanish text)
  activity_type = case week.week_type
    when "regular" then "Regular"
    when "recovery_process" then "Recuperación - Proceso"
    when "recovery_evaluation" then "Recuperación - Evaluación"
    else "Regular"
  end

  # Extract competencies and indicators (truncated to 200 chars)
  module_competency = modular_certification&.competencies&.truncate(200) || "-"
  employability_competency = academic_program.employability_competencies&.first&.truncate(200) || "-"
  capacity_description = didactic_unit.capacity_description&.truncate(200) || "-"

  # Get first indicator from didactic unit (JSONB array)
  capacity_indicator = if didactic_unit.indicators.present? && didactic_unit.indicators.first
    didactic_unit.indicators.first["description"]&.truncate(200) || "-"
  else
    "-"
  end

  session_indicator = week.session_indicators&.truncate(200) || "-"
%>
```

## Data Models

### Relevant Model Fields

**SyllabusWeek**:
- `week_number` (integer, 1-18)
- `week_type` (enum: regular, recovery_process, recovery_evaluation)
- `start_date` (date)
- `end_date` (date)
- `capacity_indicator` (text)
- `learning_session` (string) - Session title
- `session_indicators` (text) - Session-specific indicators
- `syllabus_id` (foreign key)

**DidacticUnit**:
- `name` (string)
- `code` (string)
- `capacity_description` (text)
- `recommended_semester` (integer, 1-6)
- `total_hours` (integer)
- `indicators` (jsonb array: `[{description: string, contents: string}]`)

**ModularCertification**:
- `name` (string)
- `competencies` (text)

**AcademicProgram**:
- `name` (string)
- `employability_competencies` (jsonb array of strings)

**AcademicPeriod**:
- `code` (string)

**TeachingAssignment**:
- `formal_name` (string, nullable)
- `display_formal_name` (method: returns formal_name or user.display_name)

### Data Availability

| Field | Source | Nullable | Fallback |
|-------|--------|----------|----------|
| Programa de Estudios | `academic_program.name` | No | - |
| Módulo formativo | `modular_certification.name` | Yes | "-" |
| Competencia del módulo | `modular_certification.competencies` | Yes | "-" |
| Competencia empleabilidad | `academic_program.employability_competencies[0]` | Yes | "-" |
| Unidad Didáctica | `didactic_unit.name` | No | - |
| Periodo Lectivo | `academic_period.code` | No | - |
| Periodo Académico | `didactic_unit.recommended_semester` | Yes | "-" |
| Capacidad UD | `didactic_unit.capacity_description` | Yes | "-" |
| Indicador capacidad | `didactic_unit.indicators[0][:description]` | Yes | "-" |
| Indicador sesión | `week.session_indicators` | Yes | "-" |
| Sesión aprendizaje | `week.learning_session` | Yes | "-" |
| Fechas desarrollo | `week.start_date`, `week.end_date` | No | - |
| Tipo actividad | `week.week_type` | No | "Regular" |
| Horas pedagógicas | `didactic_unit.total_hours / 16` | Yes | "0" |
| Docente | `teaching_assignment.display_formal_name` | No | user.display_name |

## Error Handling

### Missing Relationships

**Scenario**: `modular_certification` is nil (didactic unit without module)

**Handling**:
```ruby
modular_certification&.name || "-"
modular_certification&.competencies&.truncate(200) || "-"
```

**Scenario**: `employability_competencies` is empty array

**Handling**:
```ruby
academic_program.employability_competencies&.first&.truncate(200) || "-"
```

**Scenario**: `indicators` JSONB array is empty or nil

**Handling**:
```ruby
if didactic_unit.indicators.present? && didactic_unit.indicators.first
  didactic_unit.indicators.first["description"]&.truncate(200) || "-"
else
  "-"
end
```

### Null Values

All nullable fields use the safe navigation operator (`&.`) and provide a dash "-" as fallback:

```ruby
field_value = object&.attribute&.truncate(200) || "-"
```

### Date Formatting

Dates are formatted using I18n localization:

```ruby
l(week.start_date, format: :long)  # "15 de marzo de 2025"
```

If date is nil (should not happen due to validations), Rails will raise an error. This is intentional to catch data integrity issues.

## Testing Strategy

### Visual Testing

1. **Table Structure**
   - [ ] Table renders with 15 rows
   - [ ] Label column is 40% width, value column is 60%
   - [ ] Borders and rounded corners match syllabus style
   - [ ] Responsive behavior on mobile (horizontal scroll)

2. **Data Display**
   - [ ] All fields show correct data from database
   - [ ] Null values display as "-"
   - [ ] Long text is truncated to 200 characters
   - [ ] Dates are formatted in Spanish long format
   - [ ] Roman numerals display correctly (I-VI)
   - [ ] Weekly hours calculation is correct (total_hours / 16)

3. **Integration**
   - [ ] Section appears as first section in learning session view
   - [ ] Section uses section_block partial correctly
   - [ ] Visual consistency with syllabus general info section
   - [ ] No layout breaks on different screen sizes

### Data Integrity Testing

Test with different data scenarios:

1. **Complete Data**: All fields populated
2. **Minimal Data**: Only required fields (no module, no competencies, no indicators)
3. **Edge Cases**:
   - Didactic unit without modular certification
   - Academic program without employability competencies
   - Didactic unit without indicators
   - Week without learning_session or session_indicators

### Functional Testing

```ruby
# spec/views/app/learning_sessions/_learning_session_general_info.html.erb_spec.rb

RSpec.describe "app/learning_sessions/_learning_session_general_info", type: :view do
  let(:organization) { create(:organization) }
  let(:academic_program) { create(:academic_program, organization: organization) }
  let(:curriculum_plan) { create(:curriculum_plan, academic_program: academic_program) }
  let(:modular_certification) { create(:modular_certification, curriculum_plan: curriculum_plan) }
  let(:didactic_unit) { create(:didactic_unit, curriculum_plan: curriculum_plan, modular_certification: modular_certification) }
  let(:academic_period) { create(:academic_period, organization: organization) }
  let(:course_offering) { create(:course_offering, academic_period: academic_period, didactic_unit: didactic_unit) }
  let(:user) { create(:user) }
  let(:teaching_assignment) { create(:teaching_assignment, course_offering: course_offering, user: user) }
  let(:syllabus) { create(:syllabus, teaching_assignment: teaching_assignment) }
  let(:week) { create(:syllabus_week, syllabus: syllabus) }

  it "renders the general information table" do
    render partial: "app/learning_sessions/learning_session_general_info", locals: { week: week }

    expect(rendered).to have_selector("table")
    expect(rendered).to have_content("Programa de Estudios")
    expect(rendered).to have_content(academic_program.name)
  end

  context "when modular certification is nil" do
    let(:didactic_unit) { create(:didactic_unit, curriculum_plan: curriculum_plan, modular_certification: nil) }

    it "displays dash for module fields" do
      render partial: "app/learning_sessions/learning_session_general_info", locals: { week: week }

      # Should show dash for module name and competencies
      expect(rendered).to have_content("-")
    end
  end
end
```

## Dependencies

### Existing Dependencies (No changes needed)

- **Rails 8.1**: Framework base
- **Tailwind CSS 4.3**: Styling
- **I18n**: Date formatting only (I18n.l for dates)
- **Design System helpers**: `card_classes`, `input_classes`

### Text Labels (Spanish Only)

All labels are written directly in Spanish in the HTML (no i18n):

- "1.1. Programa de Estudios"
- "1.2. Módulo formativo"
- "1.3. Competencia del módulo"
- "1.4. Competencia para la empleabilidad"
- "1.5. Unidad Didáctica"
- "1.6. Periodo Lectivo"
- "1.7. Periodo Académico"
- "1.8. Capacidad de la unidad didáctica"
- "1.9. Indicador de logro de la capacidad"
- "1.10. Indicador de logro vinculado a la sesión de aprendizaje"
- "1.11. Sesión de aprendizaje"
- "1.12. Fechas de desarrollo"
- "1.13. Tipo de actividad"
- "1.14. Horas de dedicación pedagógica"
- "1.15. Docente responsable"

**Note**: Aurora16 is Spanish-only. We do NOT use i18n for static text. Only use `I18n.l()` for date formatting.

### New View Files Required

1. `app/views/app/learning_sessions/_learning_session_general_info.html.erb` - Main partial

### Modified View Files

1. `app/views/app/learning_sessions/show.html.erb` - Update Section 1 to use new partial

## Documentation Structure

### Developer Documentation

Update `docs/LEARNING_SESSIONS.md`:

```markdown
## General Information Section

The general information section displays contextual data for the learning session.

### Data Sources

All data is obtained through the relationship chain:
- `SyllabusWeek` → `Syllabus` → `TeachingAssignment` → `CourseOffering` → `DidacticUnit` / `AcademicPeriod`

### Fields Displayed

1. Academic Program name
2. Modular Certification name
3. Module competency (truncated to 200 chars)
4. Employability competency (truncated to 200 chars)
5. Didactic Unit name
6. Academic Period code
7. Semester (Roman numerals I-VI)
8. Unit capacity description (truncated to 200 chars)
9. Capacity indicator (truncated to 200 chars)
10. Session indicator (truncated to 200 chars)
11. Learning session title
12. Development dates (formatted)
13. Activity type (translated)
14. Pedagogical hours (calculated: total_hours / 16)
15. Teacher name

### Null Handling

All nullable fields display "-" when empty. Required fields will raise errors if missing (intentional for data integrity).
```

## Implementation Phases

### Phase 1: Create General Info Partial (BOLT-001 to BOLT-002)
- Create `_learning_session_general_info.html.erb`
- Extract all data through relationship chain
- Implement table structure with 15 rows
- Write all labels directly in Spanish (no i18n)

### Phase 2: Populate Table Rows (BOLT-003 to BOLT-005)
- Add rows 1-5 (program, module, competencies, unit)
- Add rows 6-10 (periods, capacity, indicators)
- Add rows 11-15 (session, dates, activity, hours, teacher)

### Phase 3: Integrate with Show View (BOLT-006)
- Modify `show.html.erb` to use new partial
- Update section_block call for Section 1

### Phase 4: Handle Edge Cases (BOLT-007)
- Add null checks for all nullable fields
- Implement truncation for long text fields
- Add fallback values ("-")

### Phase 5: Testing and Verification (BOLT-008 to BOLT-009)
- Test responsive design and accessibility
- Test with different data scenarios
- Verify visual consistency with syllabus

## Rationale for Key Decisions

### 1. Separate Partial for General Info

**Decision**: Create `_learning_session_general_info.html.erb` instead of inline code

**Rationale**:
- Encapsulates complex data extraction logic
- Reusable if needed in other views
- Easier to test in isolation
- Keeps `show.html.erb` clean and readable
- Follows Rails convention of partials for complex sections

### 2. Always Display General Info

**Decision**: Show general info regardless of learning session status

**Rationale**:
- Data comes from database relationships, not generated content
- Always available (not dependent on AI generation)
- Provides context even when session content is pending
- Matches user expectation: "I want to see what session this is"

### 3. Truncate Long Text to 200 Characters

**Decision**: Limit competencies, indicators, and descriptions to 200 chars

**Rationale**:
- Prevents table from becoming too tall
- Maintains readability and scannability
- Full text is available in syllabus view if needed
- 200 chars is enough to understand the content
- Consistent with common UX patterns for summary views

### 4. Use Dash "-" for Null Values

**Decision**: Display "-" instead of empty cells or "N/A"

**Rationale**:
- Cleaner visual appearance
- Shorter than "N/A" or "No disponible"
- Consistent with syllabus general info section
- Clear indication that field is intentionally empty
- Follows Design System conventions

### 5. Calculate Weekly Hours (total_hours / 16)

**Decision**: Divide semester total hours by 16 weeks

**Rationale**:
- Matches calculation used in syllabus general info
- 16 weeks is standard semester length in Peruvian technical education
- Provides relevant context for session planning
- Consistent with existing codebase logic

### 6. Roman Numerals for Semester

**Decision**: Display semester as I, II, III, IV, V, VI

**Rationale**:
- Matches format used in syllabus
- Standard notation in Peruvian education system
- More formal and professional appearance
- Consistent with user expectations

### 7. Reuse Syllabus Table Styling

**Decision**: Apply exact same CSS classes as syllabus general info table

**Rationale**:
- Visual consistency across the application
- Users already familiar with the format
- Reduces cognitive load
- Leverages existing Design System components
- No need to create new styles

### 8. Extract Data at Partial Level

**Decision**: Extract all data variables in the partial, not in controller

**Rationale**:
- Keeps controller thin (follows Rails best practices)
- Data extraction is view-specific logic
- Easier to modify without touching controller
- Partial is self-contained and portable
- Follows convention used in syllabus partials

### 9. Write Labels Directly in Spanish (No i18n)

**Decision**: All field labels are written directly in Spanish in the HTML

**Rationale**:
- Aurora16 is Spanish-only, no internationalization needed
- Simpler code without i18n overhead
- Faster development (no translation files to maintain)
- Easier to read and understand the code
- Follows project convention (see steering rule: no-i18n-spanish-only.md)

### 10. Safe Navigation Operator for All Nullable Fields

**Decision**: Use `&.` for all potentially nil values

**Rationale**:
- Prevents NoMethodError exceptions
- Cleaner than explicit nil checks
- Ruby 2.3+ feature, safe to use
- Consistent with modern Ruby style
- Graceful degradation for missing data
