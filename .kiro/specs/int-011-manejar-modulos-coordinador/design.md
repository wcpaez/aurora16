# Design Document

## Overview

Este documento describe el diseño técnico para implementar la gestión completa de módulos formativos (modular certifications) dentro del namespace de coordinador en Aurora16. La solución replica la funcionalidad existente en el namespace administrativo, adaptándola al contexto del coordinador académico.

La implementación se basa en el patrón MVC de Rails, utilizando nested resources para mantener la jerarquía curriculum_plan → modular_certifications, y reutilizando las validaciones y lógica de negocio existentes en el modelo ModularCertification.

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
│                          │ nested routes                     │
│                          ▼                                   │
│  ┌──────────────────────────────────────────────────────┐  │
│  │  ModularCertificationsController (NEW)               │  │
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
│  │  ModularCertification Model (existing)               │  │
│  │  - validations                                       │  │
│  │  - associations                                      │  │
│  │  - business logic                                    │  │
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

**Example: Create Modular Certification**
1. User clicks "Nuevo Módulo" button
2. GET /coordinator/curriculum_plans/:id/modular_certifications/new
3. ModularCertificationsController#new renders form
4. User submits form
5. POST /coordinator/curriculum_plans/:id/modular_certifications
6. ModularCertificationsController#create validates and saves
7. Redirect to curriculum_plan show with flash message

## Components and Interfaces

### 1. Routes (config/routes.rb)

**New nested routes under coordinator namespace:**

```ruby
namespace :coordinator do
  resources :curriculum_plans, only: [:show, :new, :create, :edit, :update] do
    resources :modular_certifications, only: [:new, :create, :edit, :update, :destroy]
  end
end
```

**Generated routes:**
- GET    /coordinator/curriculum_plans/:curriculum_plan_id/modular_certifications/new
- POST   /coordinator/curriculum_plans/:curriculum_plan_id/modular_certifications
- GET    /coordinator/curriculum_plans/:curriculum_plan_id/modular_certifications/:id/edit
- PATCH  /coordinator/curriculum_plans/:curriculum_plan_id/modular_certifications/:id
- DELETE /coordinator/curriculum_plans/:curriculum_plan_id/modular_certifications/:id

### 2. Controller (app/controllers/coordinator/modular_certifications_controller.rb)

**New controller with CRUD actions:**

```ruby
module Coordinator
  class ModularCertificationsController < BaseController
    before_action :set_academic_program
    before_action :validate_coordinator_ownership
    before_action :set_curriculum_plan
    before_action :validate_curriculum_plan_ownership
    before_action :set_modular_certification, only: [:edit, :update, :destroy]

    # Actions: new, create, edit, update, destroy
  end
end
```

**Key responsibilities:**
- Load and validate academic program ownership
- Load and validate curriculum plan ownership
- Load modular certification for edit/update/destroy
- Handle form submissions with proper error handling
- Redirect to curriculum plan show after successful operations
- Display flash messages for user feedback

**Security validations:**
1. Coordinator must have an assigned academic program
2. Curriculum plan must belong to coordinator's academic program
3. Modular certification must belong to the curriculum plan

### 3. Views

**Directory structure:**
```
app/views/coordinator/modular_certifications/
├── new.html.erb
├── edit.html.erb
└── _form.html.erb
```

**View responsibilities:**

**new.html.erb:**
- Display page title and breadcrumb
- Render form partial
- Show cancel link back to curriculum plan

**edit.html.erb:**
- Display page title and breadcrumb
- Render form partial with existing data
- Show cancel link back to curriculum plan

**_form.html.erb:**
- Form fields: name, position, duration_hours, competencies
- Display validation errors
- Submit button (context-aware: "Crear" vs "Actualizar")
- Cancel button
- Use design system helpers for styling

**Enhanced show.html.erb (existing):**
- Add "Nuevo Módulo" button in header
- Add edit and delete icons for each module
- Add confirmation dialog for delete action
- Update empty state with actionable CTA

### 4. Model (existing - no changes needed)

**ModularCertification model already provides:**
- Validations (name, position presence and uniqueness)
- Associations (belongs_to :curriculum_plan, has_many :didactic_units)
- Default scope (order by position)
- Deletion restriction when has didactic_units

## Data Models

### ModularCertification (existing)

```ruby
# Table: modular_certifications
# Columns:
#   id                  :bigint
#   curriculum_plan_id  :bigint (foreign key)
#   name                :string (required)
#   position            :integer (required, unique per curriculum_plan)
#   duration_hours      :integer (optional)
#   competencies        :text (optional)
#   created_at          :datetime
#   updated_at          :datetime
```

**Associations:**
- belongs_to :curriculum_plan
- has_many :didactic_units (dependent: restrict_with_error)

**Validations:**
- name: presence
- position: presence, uniqueness scoped to curriculum_plan_id

**Default scope:**
- order(position: :asc)

### CurriculumPlan (existing)

**Relevant associations:**
- has_many :modular_certifications (dependent: destroy)
- belongs_to :academic_program

### AcademicProgram (existing)

**Relevant associations:**
- belongs_to :coordinator (class_name: "User", optional: true)
- has_many :curriculum_plans

## Error Handling

### Validation Errors

**Scenario:** Form submission with invalid data
- **Handling:** Re-render form with error messages
- **Status:** 422 Unprocessable Entity
- **Flash:** flash.now[:error] with generic message
- **Display:** Individual field errors shown inline

**Example errors:**
- Name can't be blank
- Position can't be blank
- Position has already been taken

### Authorization Errors

**Scenario 1:** Coordinator without assigned program
- **Handling:** Redirect to coordinator dashboard
- **Flash:** "No tienes un programa académico asignado."

**Scenario 2:** Curriculum plan doesn't belong to coordinator's program
- **Handling:** Redirect to coordinator dashboard
- **Flash:** "No tienes permisos para acceder a este plan curricular."

**Scenario 3:** Modular certification not found
- **Handling:** Redirect to curriculum plan show
- **Flash:** "Módulo formativo no encontrado."

### Deletion Errors

**Scenario:** Attempting to delete module with associated didactic units
- **Handling:** Catch ActiveRecord::DeleteRestrictionError
- **Redirect:** Back to curriculum plan show
- **Flash:** "No se puede eliminar el módulo formativo porque tiene unidades didácticas asociadas."

### Success Messages

- **Create:** "Módulo formativo creado exitosamente."
- **Update:** "Módulo formativo actualizado exitosamente."
- **Delete:** "Módulo formativo eliminado exitosamente."

## Testing Strategy

### Request Specs (RSpec)

**File:** spec/requests/coordinator/modular_certifications_spec.rb

**Test coverage:**

1. **Authorization tests:**
   - Redirects when coordinator has no assigned program
   - Redirects when curriculum plan doesn't belong to coordinator's program
   - Allows access when coordinator owns the program

2. **GET #new:**
   - Renders new form successfully
   - Pre-fills next available position

3. **POST #create:**
   - Creates modular certification with valid params
   - Redirects to curriculum plan show
   - Displays success message
   - Re-renders form with invalid params
   - Displays error messages

4. **GET #edit:**
   - Renders edit form successfully
   - Pre-fills form with existing data

5. **PATCH #update:**
   - Updates modular certification with valid params
   - Redirects to curriculum plan show
   - Displays success message
   - Re-renders form with invalid params
   - Displays error messages

6. **DELETE #destroy:**
   - Deletes modular certification successfully
   - Redirects to curriculum plan show
   - Displays success message
   - Prevents deletion when has didactic units
   - Displays error message

### Model Tests (existing)

No new model tests needed - ModularCertification model already has comprehensive test coverage.

## Dependencies

### Gems (existing)

No new gem dependencies required. Uses existing Rails stack:
- Rails 8.1
- Turbo Rails (for form submissions)
- Stimulus (for confirmation dialogs)

### Models (existing)

- ModularCertification
- CurriculumPlan
- AcademicProgram
- User

### Controllers (existing)

- Coordinator::BaseController (parent controller)

### Helpers (existing)

- Design system helpers (button_classes, card_classes, badge_classes, input_classes)

## Implementation Phases

### Phase 1: Routes and Controller Structure
1. Add nested routes in config/routes.rb
2. Create ModularCertificationsController with empty actions
3. Add before_action filters for authorization

### Phase 2: Controller Actions
1. Implement new action
2. Implement create action
3. Implement edit action
4. Implement update action
5. Implement destroy action
6. Add private helper methods

### Phase 3: Views
1. Create new.html.erb
2. Create edit.html.erb
3. Create _form.html.erb partial
4. Enhance curriculum_plans/show.html.erb

### Phase 4: Testing
1. Write request specs for authorization
2. Write request specs for CRUD actions
3. Test error handling scenarios
4. Test success scenarios

### Phase 5: UI Polish
1. Add confirmation dialog for delete
2. Improve empty state messaging
3. Add loading states (if needed)
4. Test responsive design

## Rationale for Key Decisions

### Decision 1: Nested Resources

**Rationale:** Using nested resources (/curriculum_plans/:id/modular_certifications) maintains clear hierarchy and automatically provides curriculum_plan_id context. This follows Rails conventions and makes authorization checks straightforward.

**Alternative considered:** Flat routes with curriculum_plan_id as parameter. Rejected because nested routes better express the domain relationship.

### Decision 2: Separate Controller

**Rationale:** Creating a dedicated ModularCertificationsController keeps concerns separated and follows single responsibility principle. Each controller manages one resource type.

**Alternative considered:** Adding actions to CurriculumPlansController. Rejected because it would make the controller too large and violate SRP.

### Decision 3: Reuse Existing Model

**Rationale:** ModularCertification model already has all necessary validations and business logic. No changes needed - just use it from coordinator namespace.

**Alternative considered:** Creating coordinator-specific model wrapper. Rejected as unnecessary complexity.

### Decision 4: Form Partial

**Rationale:** Using a shared _form.html.erb partial between new and edit views follows DRY principle and ensures consistency.

**Alternative considered:** Separate forms for new and edit. Rejected because forms are identical except for submit button text and URL.

### Decision 5: Flash Messages in Spanish

**Rationale:** Application is Spanish-only (per project conventions). All user-facing messages must be in Spanish.

**Alternative considered:** Using i18n. Rejected because project explicitly uses Spanish only.

### Decision 6: Turbo Confirm for Delete

**Rationale:** Using data-turbo-confirm provides native Rails confirmation dialog without custom JavaScript. Simple and effective.

**Alternative considered:** Custom modal component. Rejected as over-engineering for this use case.

### Decision 7: Redirect After Success

**Rationale:** Redirecting to curriculum plan show after create/update/destroy provides context and shows the result of the action. Follows Post-Redirect-Get pattern.

**Alternative considered:** Staying on form page. Rejected because user needs to see updated curriculum plan structure.

### Decision 8: Position Auto-Suggestion

**Rationale:** Pre-filling position field with next available number (max + 1) improves UX and reduces errors.

**Alternative considered:** Requiring manual position entry. Rejected because it's error-prone and tedious.

## UI/UX Considerations

### Visual Consistency

- Use same design system components as rest of coordinator namespace
- Match card styling, button variants, and spacing
- Maintain consistent breadcrumb navigation

### User Feedback

- Clear success/error messages
- Inline validation errors on form fields
- Confirmation dialog before destructive actions

### Accessibility

- Proper form labels and ARIA attributes
- Keyboard navigation support
- Focus management after actions

### Responsive Design

- Forms work on mobile and desktop
- Touch-friendly button sizes
- Readable text at all viewport sizes

### Empty States

- Clear messaging when no modules exist
- Actionable CTA to create first module
- Helpful context about what modules are

## Security Considerations

### Authorization Layers

1. **Coordinator authentication:** Handled by BaseController
2. **Program ownership:** Validated in before_action
3. **Curriculum plan ownership:** Validated in before_action
4. **Modular certification ownership:** Implicitly validated through curriculum plan

### CSRF Protection

- Rails CSRF tokens automatically included in forms
- Turbo handles token refresh

### Mass Assignment Protection

- Strong parameters whitelist only allowed attributes
- No sensitive fields exposed

### SQL Injection Prevention

- ActiveRecord parameterized queries
- No raw SQL in controller

## Performance Considerations

### Database Queries

- Use includes/eager loading to prevent N+1 queries
- Already implemented in CurriculumPlansController#show

### Caching

- No caching needed for coordinator namespace (low traffic)
- Database queries are simple and fast

### Asset Loading

- Reuse existing Stimulus controllers
- No new JavaScript needed

## Monitoring and Logging

### Error Tracking

- Sentry automatically captures exceptions
- Flash messages provide user-friendly error context

### Audit Trail

- ActiveRecord timestamps track created_at/updated_at
- No additional audit logging needed for this feature

## Future Enhancements (Out of Scope)

- Drag-and-drop reordering of modules
- Bulk import of modules from Excel
- Module duplication feature
- Module templates
- Inline editing of module name
- Module archiving (soft delete)

These enhancements are not part of INT-011 but could be considered for future iterations.
