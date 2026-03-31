# Design Document

## Overview

Este documento describe el diseño técnico para implementar la gestión completa de unidades didácticas dentro de módulos formativos (modular certifications) en el namespace de coordinador en Aurora16. La solución replica la funcionalidad existente en el namespace administrativo, adaptándola al contexto del coordinador académico.

La implementación se basa en el patrón MVC de Rails, utilizando nested resources para mantener la jerarquía modular_certification → didactic_units, y reutilizando las validaciones y lógica de negocio existentes en el modelo DidacticUnit.

## Architecture

### High-Level Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                    Coordinator Namespace                     │
├─────────────────────────────────────────────────────────────┤
│                                                              │
│  ┌──────────────────────────────────────────────────────┐  │
│  │  CurriculumPlansController                           │  │
│  │  - show (existing, enhanced)                         │  │
│  └──────────────────────────────────────────────────────┘  │
│                          │                                   │
│                          │ displays                          │
│                          ▼                                   │
│  ┌──────────────────────────────────────────────────────┐  │
│  │  ModularCertificationsController (existing)          │  │
│  │  - manages modular certifications                    │  │
│  └──────────────────────────────────────────────────────┘  │
│                          │                                   │
│                          │ nested routes                     │
│                          ▼                                   │
│  ┌──────────────────────────────────────────────────────┐  │
│  │  DidacticUnitsController (NEW)                       │  │
│  │  - new                                               │  │
│  │  - create                                            │  │
│  │  - edit                                              │  │
│  │  - update                                            │  │
│  │  - destroy                                           │  │
│  └──────────────────────────────────────────────────────┘  │
│                          │                                   │
│                          │ uses                              │
│                          ▼                                   │
│  ┌──────────────────────────────────────────────────────┐  │
│  │  DidacticUnit Model (existing)                       │  │
│  │  - validations                                       │  │
│  │  - associations                                      │  │
│  │  - business logic                                    │  │
│  │  - JSONB indicators                                  │  │
│  │  - calculate_totals callback                         │  │
│  └──────────────────────────────────────────────────────┘  │
│                                                              │
└─────────────────────────────────────────────────────────────┘
```

### Request Flow

```
User Action → Route → Controller → Model → Database
                ↓
            View ← Controller ← Model
```

**Example: Create Didactic Unit**
1. User clicks "Agregar Unidad" button in module section
2. GET /coordinator/modular_certifications/:id/didactic_units/new
3. DidacticUnitsController#new renders form
4. User submits form with indicators
5. POST /coordinator/modular_certifications/:id/didactic_units
6. DidacticUnitsController#create validates and saves
7. Redirect to curriculum_plan show with flash message

## Components and Interfaces

### 1. Routes (config/routes.rb)

**New nested routes under coordinator namespace:**

```ruby
namespace :coordinator do
  resources :curriculum_plans, only: [:show, :new, :create, :edit, :update] do
    resources :modular_certifications, only: [:new, :create, :edit, :update, :destroy]
  end

  resources :modular_certifications, only: [] do
    resources :didactic_units, only: [:new, :create, :edit, :update, :destroy]
  end
end
```

**Generated routes:**
- GET    /coordinator/modular_certifications/:modular_certification_id/didactic_units/new
- POST   /coordinator/modular_certifications/:modular_certification_id/didactic_units
- GET    /coordinator/modular_certifications/:modular_certification_id/didactic_units/:id/edit
- PATCH  /coordinator/modular_certifications/:modular_certification_id/didactic_units/:id
- DELETE /coordinator/modular_certifications/:modular_certification_id/didactic_units/:id

### 2. Controller (app/controllers/coordinator/didactic_units_controller.rb)

**New controller with CRUD actions:**

```ruby
module Coordinator
  class DidacticUnitsController < BaseController
    before_action :set_academic_program
    before_action :validate_coordinator_ownership
    before_action :set_modular_certification
    before_action :validate_modular_certification_ownership
    before_action :set_didactic_unit, only: [:edit, :update, :destroy]

    # Actions: new, create, edit, update, destroy
  end
end
```

**Key responsibilities:**
- Load and validate academic program ownership
- Load and validate modular certification ownership (via curriculum plan)
- Load didactic unit for edit/update/destroy
- Handle form submissions with proper error handling
- Handle indicators_attributes for JSONB array
- Redirect to curriculum plan show after successful operations
- Display flash messages for user feedback

**Security validations:**
1. Coordinator must have an assigned academic program
2. Modular certification must belong to coordinator's academic program curriculum plan
3. Didactic unit must belong to the modular certification

### 3. Views

**Directory structure:**
```
app/views/coordinator/didactic_units/
├── new.html.erb
├── edit.html.erb
└── _form.html.erb
```

**View responsibilities:**

**new.html.erb:**
- Display page title and breadcrumb
- Show modular certification context
- Render form partial
- Show cancel link back to curriculum plan

**edit.html.erb:**
- Display page title and breadcrumb
- Show modular certification context
- Render form partial with existing data
- Show cancel link back to curriculum plan

**_form.html.erb:**
- Form fields: name, code, recommended_semester
- Credits section: theoretical_credits, practical_credits, total (calculated)
- Hours section: theoretical_hours, practical_hours, total (calculated)
- Capacity fields: capacity_type (select), capacity_description (textarea)
- Dynamic indicators section with nested fields
- Display validation errors
- Submit button (context-aware: "Crear Unidad" vs "Actualizar")
- Cancel button
- Use design system helpers for styling
- Use Stimulus controllers: totals, nested-fields, auto-resize

**Enhanced show.html.erb (existing):**
- Add "Agregar Unidad" button for each module
- Display didactic units list under each module
- Add edit and delete icons for each unit
- Add confirmation dialog for delete action
- Update empty state with actionable CTA

### 4. Model (existing - no changes needed)

**DidacticUnit model already provides:**
- Validations (name, code, capacity_type presence; code uniqueness per curriculum_plan)
- Associations (belongs_to :modular_certification, belongs_to :curriculum_plan, has_many :course_offerings)
- JSONB indicators field with indicators_attributes= helper
- Enum capacity_type (technical, employability)
- before_save :calculate_totals callback
- Deletion restriction when has course_offerings

## Data Models

### DidacticUnit (existing)

```ruby
# Table: didactic_units
# Columns:
#   id                      :bigint
#   modular_certification_id :bigint (foreign key)
#   curriculum_plan_id      :bigint (foreign key)
#   name                    :string (required)
#   code                    :string (required, unique per curriculum_plan)
#   capacity_type           :string (enum: technical, employability, required)
#   capacity_description    :text (optional)
#   theoretical_credits     :integer (default: 0)
#   practical_credits       :integer (default: 0)
#   credits                 :integer (calculated)
#   theoretical_hours       :integer (default: 0)
#   practical_hours         :integer (default: 0)
#   total_hours             :integer (calculated)
#   recommended_semester    :integer (optional)
#   indicators              :jsonb (array of {description, contents}, default: [])
#   created_at              :datetime
#   updated_at              :datetime
```

**Associations:**
- belongs_to :modular_certification
- belongs_to :curriculum_plan
- has_many :course_offerings (dependent: restrict_with_error)

**Validations:**
- name, code, capacity_type: presence
- code: uniqueness scoped to curriculum_plan_id
- theoretical_credits, practical_credits, theoretical_hours, practical_hours: numericality >= 0, allow_nil

**Callbacks:**
- before_save :calculate_totals (sums credits and hours)

**Methods:**
- indicators: returns super || []
- indicators_attributes=(attributes): helper for form params

### ModularCertification (existing)

**Relevant associations:**
- has_many :didactic_units (dependent: destroy)
- belongs_to :curriculum_plan

### CurriculumPlan (existing)

**Relevant associations:**
- has_many :modular_certifications
- has_many :didactic_units
- belongs_to :academic_program

## Error Handling

### Validation Errors

**Scenario:** Form submission with invalid data
- **Handling:** Re-render form with error messages
- **Status:** 422 Unprocessable Entity
- **Flash:** flash.now[:error] with generic message
- **Display:** Individual field errors shown inline

**Example errors:**
- Name can't be blank
- Code can't be blank
- Code has already been taken
- Capacity type can't be blank

### Authorization Errors

**Scenario 1:** Coordinator without assigned program
- **Handling:** Redirect to coordinator dashboard
- **Flash:** "No tienes un programa académico asignado."

**Scenario 2:** Modular certification doesn't belong to coordinator's program
- **Handling:** Redirect to coordinator dashboard
- **Flash:** "No tienes permisos para acceder a este módulo formativo."

**Scenario 3:** Didactic unit not found
- **Handling:** Redirect to curriculum plan show
- **Flash:** "Unidad didáctica no encontrada."

### Deletion Errors

**Scenario:** Attempting to delete unit with associated course offerings
- **Handling:** Catch ActiveRecord::DeleteRestrictionError
- **Redirect:** Back to curriculum plan show
- **Flash:** "No se puede eliminar la unidad didáctica porque tiene ofertas de curso asociadas."

### Success Messages

- **Create:** "Unidad didáctica creada exitosamente."
- **Update:** "Unidad didáctica actualizada exitosamente."
- **Delete:** "Unidad didáctica eliminada exitosamente."

## Testing Strategy

### Request Specs (RSpec)

**File:** spec/requests/coordinator/didactic_units_spec.rb

**Test coverage:**

1. **Authorization tests:**
   - Redirects when coordinator has no assigned program
   - Redirects when modular certification doesn't belong to coordinator's program
   - Allows access when coordinator owns the program

2. **GET #new:**
   - Renders new form successfully
   - Pre-fills curriculum_plan_id from modular_certification

3. **POST #create:**
   - Creates didactic unit with valid params
   - Creates didactic unit with indicators
   - Redirects to curriculum plan show
   - Displays success message
   - Re-renders form with invalid params
   - Displays error messages

4. **GET #edit:**
   - Renders edit form successfully
   - Pre-fills form with existing data including indicators

5. **PATCH #update:**
   - Updates didactic unit with valid params
   - Updates indicators correctly
   - Redirects to curriculum plan show
   - Displays success message
   - Re-renders form with invalid params
   - Displays error messages

6. **DELETE #destroy:**
   - Deletes didactic unit successfully
   - Redirects to curriculum plan show
   - Displays success message
   - Prevents deletion when has course offerings
   - Displays error message for restricted deletion

### Model Tests (existing)

No new model tests needed - DidacticUnit model already has comprehensive test coverage.

## Dependencies

### Gems (existing)

No new gem dependencies required. Uses existing Rails stack:
- Rails 8.1
- Turbo Rails (for form submissions)
- Stimulus (for dynamic forms)

### Models (existing)

- DidacticUnit
- ModularCertification
- CurriculumPlan
- AcademicProgram
- User

### Controllers (existing)

- Coordinator::BaseController (parent controller)
- Coordinator::CurriculumPlansController (for redirects)

### Helpers (existing)

- Design system helpers (button_classes, card_classes, badge_classes, input_classes)

### Stimulus Controllers (existing)

- totals_controller.js (for credit/hour calculations)
- nested_fields_controller.js (for dynamic indicators)
- auto_resize_controller.js (for textarea auto-resize)

## Implementation Phases

### Phase 1: Routes and Controller Structure
1. Add nested routes in config/routes.rb
2. Create DidacticUnitsController with empty actions
3. Add before_action filters for authorization

### Phase 2: Controller Actions
1. Implement new action
2. Implement create action with indicators handling
3. Implement edit action
4. Implement update action with indicators handling
5. Implement destroy action
6. Add private helper methods

### Phase 3: Views
1. Create new.html.erb
2. Create edit.html.erb
3. Create _form.html.erb partial with:
   - Basic fields
   - Credits/hours sections with totals
   - Capacity fields
   - Dynamic indicators section
4. Enhance curriculum_plans/show.html.erb

### Phase 4: Testing
1. Write request specs for authorization
2. Write request specs for CRUD actions
3. Test error handling scenarios
4. Test success scenarios
5. Test indicators handling

### Phase 5: UI Polish
1. Add confirmation dialog for delete
2. Improve empty state messaging
3. Test dynamic form interactions
4. Test responsive design

## Rationale for Key Decisions

### Decision 1: Nested Resources

**Rationale:** Using nested resources (/modular_certifications/:id/didactic_units) maintains clear hierarchy and automatically provides modular_certification_id context. This follows Rails conventions and makes authorization checks straightforward.

**Alternative considered:** Flat routes with modular_certification_id as parameter. Rejected because nested routes better express the domain relationship.

### Decision 2: Separate Controller

**Rationale:** Creating a dedicated DidacticUnitsController keeps concerns separated and follows single responsibility principle. Each controller manages one resource type.

**Alternative considered:** Adding actions to ModularCertificationsController. Rejected because it would make the controller too large and violate SRP.

### Decision 3: Reuse Existing Model

**Rationale:** DidacticUnit model already has all necessary validations, business logic, and JSONB handling. No changes needed - just use it from coordinator namespace.

**Alternative considered:** Creating coordinator-specific model wrapper. Rejected as unnecessary complexity.

### Decision 4: Form Partial

**Rationale:** Using a shared _form.html.erb partial between new and edit views follows DRY principle and ensures consistency.

**Alternative considered:** Separate forms for new and edit. Rejected because forms are identical except for submit button text and URL.

### Decision 5: Dynamic Indicators with Stimulus

**Rationale:** Using nested-fields Stimulus controller provides clean, reusable solution for managing dynamic indicator fields. Follows existing pattern in admin.

**Alternative considered:** Custom JavaScript for indicators. Rejected because Stimulus controller already exists and works well.

### Decision 6: Totals Calculation with Stimulus

**Rationale:** Using totals Stimulus controller provides real-time feedback on credit/hour totals without page reload. Improves UX significantly.

**Alternative considered:** Server-side calculation only. Rejected because it requires form submission to see totals.

### Decision 7: Flash Messages in Spanish

**Rationale:** Application is Spanish-only (per project conventions). All user-facing messages must be in Spanish.

**Alternative considered:** Using i18n. Rejected because project explicitly uses Spanish only.

### Decision 8: Turbo Confirm for Delete

**Rationale:** Using data-turbo-confirm provides native Rails confirmation dialog without custom JavaScript. Simple and effective.

**Alternative considered:** Custom modal component. Rejected as over-engineering for this use case.

### Decision 9: Redirect After Success

**Rationale:** Redirecting to curriculum plan show after create/update/destroy provides context and shows the result of the action. Follows Post-Redirect-Get pattern.

**Alternative considered:** Staying on form page. Rejected because user needs to see updated curriculum plan structure.

### Decision 10: JSONB for Indicators

**Rationale:** Indicators are already stored as JSONB in database. Using indicators_attributes= helper method provides clean interface for form params.

**Alternative considered:** Separate Indicator model. Rejected because JSONB is simpler and indicators don't need separate lifecycle.

## UI/UX Considerations

### Visual Consistency

- Use same design system components as rest of coordinator namespace
- Match card styling, button variants, and spacing
- Maintain consistent breadcrumb navigation
- Use coordinator color scheme (not admin colors)

### User Feedback

- Clear success/error messages
- Inline validation errors on form fields
- Confirmation dialog before destructive actions
- Real-time totals calculation feedback

### Accessibility

- Proper form labels and ARIA attributes
- Keyboard navigation support
- Focus management after actions
- Screen reader friendly dynamic content

### Responsive Design

- Forms work on mobile and desktop
- Touch-friendly button sizes
- Readable text at all viewport sizes
- Collapsible sections on mobile

### Empty States

- Clear messaging when no units exist in module
- Actionable CTA to create first unit
- Helpful context about what units are

### Dynamic Forms

- Smooth add/remove indicator animations
- Clear numbering of indicators
- Auto-resize textareas for better UX
- Immediate feedback on totals

## Security Considerations

### Authorization Layers

1. **Coordinator authentication:** Handled by BaseController
2. **Program ownership:** Validated in before_action
3. **Modular certification ownership:** Validated in before_action (via curriculum plan)
4. **Didactic unit ownership:** Implicitly validated through modular certification

### CSRF Protection

- Rails CSRF tokens automatically included in forms
- Turbo handles token refresh

### Mass Assignment Protection

- Strong parameters whitelist only allowed attributes
- indicators_attributes nested params properly permitted
- No sensitive fields exposed

### SQL Injection Prevention

- ActiveRecord parameterized queries
- No raw SQL in controller

## Performance Considerations

### Database Queries

- Use includes/eager loading to prevent N+1 queries
- Already implemented in CurriculumPlansController#show for modular_certifications and didactic_units

### Caching

- No caching needed for coordinator namespace (low traffic)
- Database queries are simple and fast

### Asset Loading

- Reuse existing Stimulus controllers (totals, nested-fields, auto-resize)
- No new JavaScript needed

### JSONB Performance

- JSONB indicators field is indexed
- Queries on indicators are fast
- No need for separate table joins

## Monitoring and Logging

### Error Tracking

- Sentry automatically captures exceptions
- Flash messages provide user-friendly error context

### Audit Trail

- ActiveRecord timestamps track created_at/updated_at
- No additional audit logging needed for this feature

## Future Enhancements (Out of Scope)

- Drag-and-drop reordering of units within module
- Bulk import of units from Excel
- Unit duplication feature
- Unit templates
- Inline editing of unit name
- Unit archiving (soft delete)
- Prerequisites/dependencies between units
- Visual curriculum map

These enhancements are not part of INT-012 but could be considered for future iterations.
