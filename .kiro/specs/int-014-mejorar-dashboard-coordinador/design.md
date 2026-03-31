# Design Document

## Overview

Este diseño mejora el dashboard de coordinador eliminando elementos placeholder sin funcionalidad y enriqueciendo la sección del programa académico con información resumida y expandible sobre competencias y ámbitos de desempeño.

La solución se enfoca en:
1. Limpieza del dashboard removiendo placeholders "Próximamente" y mensajes de desarrollo
2. Enriquecimiento de la cabecera del programa con datos JSONB existentes
3. Implementación de secciones colapsables usando el controlador Stimulus existente
4. Mantenimiento de la consistencia visual con el Aurora16 Design System

## Architecture

### Component Structure

```
Dashboard View (index.html.erb)
├── Academic Program Card (existing, enhanced)
│   ├── Organization Header (existing)
│   ├── Context Info (existing)
│   ├── Program Description (existing)
│   └── Competencies Summary Section (NEW)
│       ├── Competencias Específicas (collapsible)
│       ├── Competencias para la Empleabilidad (collapsible)
│       └── Ámbitos de Desempeño (collapsible)
└── Curriculum Plans Section (existing, unchanged)
```

### Data Flow

```
Controller (dashboard_controller.rb)
    ↓
View (index.html.erb)
    ↓
Academic Program Model (@academic_program)
    ↓
JSONB Fields:
    - specific_competencies (array)
    - employability_competencies (array)
    - performance_scopes (array)
    ↓
Collapsible Sections (Stimulus controller)
```

## Components and Interfaces

### 1. Dashboard Controller

**File**: `app/controllers/coordinator/dashboard_controller.rb`

**Current Implementation**: Already loads `@academic_program` and `@curriculum_plans`

**Changes**: No changes needed. The controller already provides all necessary data.

### 2. Dashboard View

**File**: `app/views/coordinator/dashboard/index.html.erb`

**Changes Required**:

1. **Remove Placeholder Cards Section**
   - Delete the entire grid section with 4 placeholder cards (Gestión de Períodos, Asignación de Docentes, Reportes, Configuración)
   - Remove the "Sección en desarrollo" info message card

2. **Add Competencies Summary Section**
   - Insert new section after Program Description
   - Display three collapsible sections for competencies and performance scopes
   - Use existing `collapsible_section_controller.js`

### 3. Collapsible Competency Component

**New Partial**: `app/views/coordinator/dashboard/_competency_section.html.erb`

**Purpose**: Reusable component for displaying collapsible competency lists

**Parameters**:
- `title` (string): Section title
- `items` (array): Array of competency/scope items
- `icon_name` (string): Icon identifier for the section
- `collapsed` (boolean, default: true): Initial collapsed state

**Structure**:
```erb
<div data-controller="collapsible-section"
     data-collapsible-section-collapsed-value="<%= collapsed %>">
  <!-- Header with count and toggle -->
  <button data-action="click->collapsible-section#toggle">
    <!-- Icon, Title, Count Badge -->
  </button>

  <!-- Collapsible Content -->
  <div data-collapsible-section-target="content">
    <% if items.present? %>
      <!-- List of items -->
    <% else %>
      <!-- Empty state -->
    <% end %>
  </div>
</div>
```

## Data Models

### Academic Program Model

**File**: `app/models/academic_program.rb`

**Existing JSONB Fields**:
- `specific_competencies` (array, default: [])
- `employability_competencies` (array, default: [])
- `performance_scopes` (array, default: [])

**Existing Methods** (already implemented):
```ruby
def specific_competencies
  super || []
end

def employability_competencies
  super || []
end

def performance_scopes
  super || []
end
```

**No changes needed**: The model already provides safe array access with default empty arrays.

## UI Design

### Competencies Summary Section Layout

```
┌─────────────────────────────────────────────────────────┐
│ Program Description (existing)                          │
└─────────────────────────────────────────────────────────┘
┌─────────────────────────────────────────────────────────┐
│ Información del Programa                                │
│                                                         │
│ ┌─────────────────────────────────────────────────────┐ │
│ │ [icon] Competencias Específicas            [3] [▼] │ │
│ │ ─────────────────────────────────────────────────── │ │
│ │ • Competencia 1 text...                            │ │
│ │ • Competencia 2 text...                            │ │
│ │ • Competencia 3 text...                            │ │
│ └─────────────────────────────────────────────────────┘ │
│                                                         │
│ ┌─────────────────────────────────────────────────────┐ │
│ │ [icon] Competencias para la Empleabilidad  [2] [▼] │ │
│ │ ─────────────────────────────────────────────────── │ │
│ │ (collapsed)                                        │ │
│ └─────────────────────────────────────────────────────┘ │
│                                                         │
│ ┌─────────────────────────────────────────────────────┐ │
│ │ [icon] Ámbitos de Desempeño                [4] [▼] │ │
│ │ ─────────────────────────────────────────────────── │ │
│ │ (collapsed)                                        │ │
│ └─────────────────────────────────────────────────────┘ │
└─────────────────────────────────────────────────────────┘
```

### Visual Specifications

**Colors** (Aurora16 Design System):
- Section background: `bg-neutral-50` (light gray)
- Border: `border-neutral-200`
- Header text: `text-neutral-900`
- Count badge: `bg-primary-100 text-primary-700`
- Empty state text: `text-neutral-500`

**Spacing**:
- Section padding: `p-6`
- Gap between sections: `space-y-3`
- Item padding: `py-2`

**Typography**:
- Section title: `text-sm font-semibold`
- Count badge: `text-xs font-medium`
- Item text: `text-sm text-neutral-600`

**Icons**:
- Competencias Específicas: `academic_cap` (graduation cap)
- Competencias para la Empleabilidad: `briefcase` (briefcase)
- Ámbitos de Desempeño: `globe` (globe)
- Collapse indicator: `chevron_down` (rotates on toggle)

## Error Handling

### Empty States

**Scenario**: Category has no items (empty array)

**Behavior**:
- Display count as "0"
- Show empty state message when expanded
- Maintain collapsible functionality
- Use consistent empty state styling

**Empty State Message**:
```
No hay [category name] registradas para este programa
```

### Missing Data

**Scenario**: JSONB field is null

**Behavior**:
- Model methods return empty array `[]`
- UI treats as empty category (count: 0)
- No error messages displayed

## Testing Strategy

### Manual Testing Checklist

1. **Placeholder Removal**
   - Verify no "Próximamente" cards visible
   - Verify "Sección en desarrollo" message removed
   - Verify dashboard shows only functional sections

2. **Competency Display**
   - Verify all three categories display with correct counts
   - Verify counts match actual data in database
   - Test with programs having 0, 1, and multiple items

3. **Collapsible Behavior**
   - Click to expand each section
   - Click to collapse each section
   - Verify smooth animation
   - Verify icon rotation

4. **Empty States**
   - Test with program having empty arrays
   - Verify empty state messages display correctly
   - Verify collapsible still works when empty

5. **Visual Consistency**
   - Verify design system components used correctly
   - Verify spacing and typography match existing sections
   - Test responsive behavior on different screen sizes

### Test Data Requirements

**Test Program 1**: Full data
- 3+ specific competencies
- 2+ employability competencies
- 4+ performance scopes

**Test Program 2**: Partial data
- 1 specific competency
- 0 employability competencies
- 2 performance scopes

**Test Program 3**: Empty data
- 0 items in all categories

## Dependencies

### Existing Dependencies (No Installation Required)

1. **Stimulus.js**: Already installed and configured
2. **Collapsible Section Controller**: Already exists at `app/javascript/controllers/collapsible_section_controller.js`
3. **Aurora16 Design System**: Already implemented with helpers in `app/helpers/design_system_helper.rb`
4. **Tailwind CSS**: Already configured

### Icon Dependencies

**Existing Icons** (in `app/views/shared/icons/`):
- `academic_cap.html.erb` (exists)
- `chevron_down.html.erb` (likely exists, verify)

**New Icons Needed** (if not existing):
- `briefcase.html.erb`
- `globe.html.erb`

## Implementation Phases

### Phase 1: Cleanup (Remove Placeholders)
- Remove placeholder cards grid section
- Remove "Sección en desarrollo" message
- Test dashboard displays correctly without removed elements

### Phase 2: Create Competency Component
- Create `_competency_section.html.erb` partial
- Implement collapsible structure with Stimulus controller
- Add empty state handling
- Verify icons exist or create missing ones

### Phase 3: Integrate into Dashboard
- Add competencies summary section to dashboard view
- Wire up three competency categories
- Test collapsible behavior
- Verify data display accuracy

### Phase 4: Visual Polish
- Apply design system styling
- Ensure responsive behavior
- Test with various data scenarios
- Verify accessibility (keyboard navigation, screen readers)

## Rationale for Key Decisions

### 1. Use Existing Collapsible Controller

**Decision**: Reuse `collapsible_section_controller.js` instead of creating new component

**Rationale**:
- Controller already exists and is tested
- Provides smooth animations
- Maintains consistency with other collapsible sections in the app
- Reduces code duplication

### 2. Create Reusable Partial

**Decision**: Create `_competency_section.html.erb` partial for competency display

**Rationale**:
- Three similar sections (DRY principle)
- Easier to maintain and update
- Consistent behavior across all competency types
- Potential reuse in other views (e.g., program edit page)

### 3. No Model Changes

**Decision**: Use existing JSONB fields without modifications

**Rationale**:
- Data structure already supports requirements
- Model methods already provide safe array access
- No database migrations needed
- Faster implementation

### 4. Default Collapsed State

**Decision**: Start all competency sections collapsed

**Rationale**:
- Reduces initial visual clutter
- Allows coordinator to focus on most relevant information
- Maintains clean dashboard appearance
- User can expand sections as needed

### 5. Remove All Placeholders

**Decision**: Complete removal instead of hiding with feature flags

**Rationale**:
- Placeholders provide no value to users
- Cleaner codebase without conditional logic
- Features can be added back when actually implemented
- Reduces maintenance burden

## Accessibility Considerations

### Keyboard Navigation
- Collapsible headers are `<button>` elements (keyboard accessible)
- Tab navigation works correctly
- Enter/Space keys toggle sections

### Screen Readers
- Use semantic HTML (`<button>`, `<ul>`, `<li>`)
- Add `aria-expanded` attribute to collapsible buttons
- Provide descriptive labels for counts

### Visual Indicators
- Clear visual feedback on hover
- Icon rotation indicates expanded/collapsed state
- Sufficient color contrast for text and badges

## Future Enhancements (Out of Scope)

1. **Inline Editing**: Allow coordinators to edit competencies directly from dashboard
2. **Drag and Drop**: Reorder competencies within categories
3. **Search/Filter**: Filter competencies by keyword
4. **Export**: Export competencies to PDF or Excel
5. **Analytics**: Show usage statistics for competencies in curriculum plans
