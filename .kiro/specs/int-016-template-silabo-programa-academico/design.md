# Design Document

## Overview

Esta solución agrega la capacidad de subir y gestionar templates de sílabo a nivel de programa académico, permitiendo que cada programa use su propio formato personalizado. Se implementará un sistema de resolución de templates con prioridad: primero se busca el template del programa académico, y si no existe, se usa el template de la organización como fallback.

La implementación seguirá el patrón existente de Active Storage usado en el modelo Organization, manteniendo consistencia en validaciones, interfaz de usuario y lógica de negocio.

## Architecture

### High-Level Flow

```
Coordinator → Edit Academic Program → Upload Template → Active Storage
                                                              ↓
                                                    academic_program.syllabus_template

Syllabus Generation → Template Resolution → Priority Check
                                                ↓
                                    1. Academic Program Template?
                                                ↓ (No)
                                    2. Organization Template?
                                                ↓ (No)
                                    3. Error: No template available
```

### Template Resolution Logic

```ruby
# Priority order:
1. academic_program.syllabus_template (highest priority)
2. organization.syllabus_template (fallback)
3. Error if neither exists
```

## Components and Interfaces

### 1. Model Layer (AcademicProgram)

**Changes to `app/models/academic_program.rb`:**

```ruby
class AcademicProgram < ApplicationRecord
  # Add Active Storage attachment
  has_one_attached :syllabus_template

  # Add validations
  validate :validate_syllabus_template_content_type, if: -> { syllabus_template.attached? }
  validate :validate_syllabus_template_size, if: -> { syllabus_template.attached? }

  private

  def validate_syllabus_template_content_type
    acceptable_types = ["application/vnd.openxmlformats-officedocument.wordprocessingml.document"]
    unless syllabus_template.content_type.in?(acceptable_types)
      errors.add(:syllabus_template, "debe ser un archivo .docx")
    end
  end

  def validate_syllabus_template_size
    if syllabus_template.byte_size > 10.megabytes
      errors.add(:syllabus_template, "debe ser menor a 10MB")
    end
  end
end
```

### 2. Controller Layer

**Changes to `app/controllers/coordinator/academic_programs_controller.rb`:**

```ruby
# Add :syllabus_template to permitted params
def academic_program_params
  permitted = params.require(:academic_program).permit(
    :name, :code, :description, :graduation_profile,
    :syllabus_template,  # NEW
    specific_competencies: [],
    performance_scopes: [],
    employability_competencies: [:title, :description]
  )
  # ... existing logic
end
```

**Authorization check (already exists):**
- `validate_coordinator_ownership` ensures only the assigned coordinator can edit
- Admin users bypass this check via `Admin::CurriculumManagement::AcademicProgramsController`

### 3. View Layer

**Changes to `app/views/coordinator/academic_programs/_form.html.erb`:**

Add new section after "Ámbitos de Desempeño":

```erb
<%# Plantilla de Sílabo %>
<div class="border-t border-slate-200 pt-6">
  <h3 class="text-lg font-semibold text-slate-900 mb-4">Plantilla de Sílabo</h3>
  <p class="text-sm text-slate-600 mb-4">
    Sube una plantilla personalizada para este programa académico.
    Si no se configura, se usará la plantilla de la organización.
  </p>

  <%= f.label :syllabus_template, "Plantilla de Sílabo (Word)", class: "block mb-2 text-sm font-medium text-slate-900" %>
  <div class="border-2 border-dashed border-slate-300 rounded-lg p-6 text-center hover:border-slate-400 transition-colors">
    <%= f.file_field :syllabus_template,
        accept: "application/vnd.openxmlformats-officedocument.wordprocessingml.document",
        class: "block w-full text-sm text-slate-500 file:mr-4 file:py-2 file:px-4 file:rounded-lg file:border-0 file:text-sm file:font-semibold file:bg-neutral-900 file:text-white hover:file:bg-neutral-800" %>
    <p class="mt-2 text-xs text-slate-500">Archivo .docx con placeholders de docxtpl (máx. 10MB)</p>
  </div>

  <% if academic_program.syllabus_template.attached? %>
    <div class="mt-4 p-4 bg-slate-50 rounded-lg">
      <p class="text-sm font-medium text-slate-900 mb-2">Plantilla actual:</p>
      <div class="flex items-center justify-between">
        <div class="flex items-center gap-2">
          <svg class="w-5 h-5 text-blue-600" fill="currentColor" viewBox="0 0 20 20">
            <path d="M4 4a2 2 0 012-2h4.586A2 2 0 0112 2.586L15.414 6A2 2 0 0116 7.414V16a2 2 0 01-2 2H6a2 2 0 01-2-2V4z"/>
          </svg>
          <span class="text-sm text-slate-700"><%= academic_program.syllabus_template.filename %></span>
          <span class="text-xs text-slate-500">(<%= number_to_human_size(academic_program.syllabus_template.byte_size) %>)</span>
        </div>
        <%= button_to "Eliminar",
            coordinator_academic_program_remove_template_path,
            method: :delete,
            data: { confirm: "¿Estás seguro de eliminar la plantilla?" },
            class: button_classes(variant: :ghost, size: :sm) + " text-red-600 hover:text-red-700" %>
      </div>
    </div>
  <% else %>
    <div class="mt-4 p-4 bg-blue-50 rounded-lg border border-blue-200">
      <p class="text-sm text-blue-800">
        <svg class="w-4 h-4 inline mr-1" fill="currentColor" viewBox="0 0 20 20">
          <path fill-rule="evenodd" d="M18 10a8 8 0 11-16 0 8 8 0 0116 0zm-7-4a1 1 0 11-2 0 1 1 0 012 0zM9 9a1 1 0 000 2v3a1 1 0 001 1h1a1 1 0 100-2v-3a1 1 0 00-1-1H9z" clip-rule="evenodd"/>
        </svg>
        No hay plantilla configurada. Se usará la plantilla de la organización.
      </p>
    </div>
  <% end %>
</div>
```

**New route for template removal:**

```ruby
# config/routes.rb
namespace :coordinator do
  resource :academic_program, only: [:edit, :update] do
    delete :remove_template
  end
end
```

**New controller action:**

```ruby
# app/controllers/coordinator/academic_programs_controller.rb
def remove_template
  if @academic_program.syllabus_template.attached?
    @academic_program.syllabus_template.purge
    flash[:success] = "Plantilla eliminada exitosamente."
  end
  redirect_to edit_coordinator_academic_program_path
end
```

### 4. Service Layer (Template Resolution)

**Changes to `app/jobs/generate_syllabus_document_job.rb`:**

```ruby
def perform(syllabus_id)
  syllabus = Syllabus.find(syllabus_id)
  organization = syllabus.organization
  academic_program = syllabus.didactic_unit.curriculum_plan.academic_program
  broadcaster = SyllabusServices::Broadcaster.new(syllabus)

  # Template resolution with priority
  template = resolve_template(academic_program, organization)

  unless template
    Rails.logger.error("No syllabus template found for syllabus #{syllabus_id}")
    broadcaster.toast(I18n.t("app.syllabus.document_no_template"), variant: :error)
    return
  end

  # Log which template is being used
  template_source = template == academic_program.syllabus_template ? "Academic Program" : "Organization"
  Rails.logger.info("Using #{template_source} template for syllabus #{syllabus_id}")

  # ... rest of existing logic using `template` instead of `organization.syllabus_template`

  template_file = Tempfile.new(["template", ".docx"])
  # ... continue with existing logic
end

private

def resolve_template(academic_program, organization)
  # Priority 1: Academic Program template
  return academic_program.syllabus_template if academic_program.syllabus_template.attached?

  # Priority 2: Organization template (fallback)
  return organization.syllabus_template if organization.syllabus_template.attached?

  # No template available
  nil
end
```

## Data Models

### AcademicProgram Model Changes

**New attachment:**
- `syllabus_template` (Active Storage attachment)

**New validations:**
- Content type: must be `.docx`
- File size: max 10MB

**No database migration needed** - Active Storage uses its own tables.

## Error Handling

### Validation Errors

1. **Invalid file type:**
   - Error message: "debe ser un archivo .docx"
   - Display in form error section

2. **File too large:**
   - Error message: "debe ser menor a 10MB"
   - Display in form error section

3. **No template available:**
   - Error message: "No hay plantilla de sílabo disponible"
   - Display as toast notification
   - Log error with syllabus ID

### Authorization Errors

1. **Non-coordinator user:**
   - Already handled by existing `validate_coordinator_ownership`
   - Redirect to coordinator dashboard

2. **Wrong coordinator:**
   - Already handled by existing validation
   - Redirect to coordinator dashboard

## Testing Strategy

### Model Tests

```ruby
# spec/models/academic_program_spec.rb
describe "syllabus_template attachment" do
  it "accepts valid .docx files"
  it "rejects non-.docx files"
  it "rejects files larger than 10MB"
  it "allows detaching template"
end
```

### Controller Tests

```ruby
# spec/requests/coordinator/academic_programs_spec.rb
describe "PATCH /coordinator/academic_program" do
  context "with syllabus_template" do
    it "attaches template successfully"
    it "rejects invalid file types"
    it "requires coordinator ownership"
  end
end

describe "DELETE /coordinator/academic_program/remove_template" do
  it "removes template successfully"
  it "requires coordinator ownership"
end
```

### Integration Tests

```ruby
# spec/jobs/generate_syllabus_document_job_spec.rb
describe "template resolution" do
  it "uses academic program template when available"
  it "falls back to organization template"
  it "fails gracefully when no template exists"
  it "logs template source"
end
```

## Dependencies

**No new gems required** - uses existing Rails and Active Storage infrastructure:
- Active Storage (already configured)
- Rails validations
- Existing authorization patterns

## Documentation Structure

### User Documentation

1. **Coordinator Guide:**
   - How to upload a syllabus template
   - Template requirements (.docx, max 10MB)
   - Priority rules (program vs organization)
   - How to remove a template

2. **Template Creation Guide:**
   - Reference existing `docs/SYLLABUS_TEMPLATE_GUIDE.md`
   - Same placeholders work for both levels
   - No changes to template format

### Developer Documentation

1. **Template Resolution Logic:**
   - Document priority order
   - Add comments in code
   - Update architecture docs

2. **Testing Guide:**
   - How to test template resolution
   - Mock Active Storage in tests

## Implementation Phases

### Phase 1: Model and Database
- Add Active Storage attachment to AcademicProgram
- Add validations for content type and size
- Write model tests

### Phase 2: Controller and Authorization
- Update coordinator controller to permit syllabus_template
- Add remove_template action
- Add route for template removal
- Write controller tests

### Phase 3: View Layer
- Update coordinator form with template upload section
- Add visual feedback for current template
- Add help text explaining priority
- Style consistently with organization form

### Phase 4: Template Resolution
- Update GenerateSyllabusDocumentJob with resolution logic
- Add logging for template source
- Handle missing template gracefully
- Write integration tests

### Phase 5: Testing and Validation
- Run full test suite
- Manual testing of upload/remove/generate flow
- Test with both template levels
- Test fallback behavior

## Rationale for Key Decisions

### 1. Active Storage for Template Management

**Decision:** Use Active Storage for academic program templates

**Rationale:**
- Consistency with existing Organization model
- Proven pattern already in production
- Handles file validation and storage automatically
- No need for custom file handling logic

### 2. Priority-Based Resolution

**Decision:** Check academic program first, then organization

**Rationale:**
- More specific templates should take precedence
- Allows gradual migration (organization template as fallback)
- Coordinator has control over their program's format
- Organization template serves as default/standard

### 3. No Template Versioning

**Decision:** Single template per program, no version history

**Rationale:**
- Keeps implementation simple (MVP approach)
- Matches existing organization template behavior
- Version control can be added later if needed
- Users can manage versions externally if required

### 4. Coordinator-Only Access

**Decision:** Only coordinators can manage their program's template

**Rationale:**
- Follows existing authorization pattern
- Coordinator is responsible for their program
- Admin can still access via admin namespace
- Clear ownership and responsibility

### 5. Explicit Template Removal

**Decision:** Provide dedicated "remove template" action

**Rationale:**
- Clear user intent to remove vs replace
- Prevents accidental removal
- Requires confirmation dialog
- Falls back to organization template automatically

### 6. Logging Template Source

**Decision:** Log which template is used for each generation

**Rationale:**
- Audit trail for troubleshooting
- Helps identify template issues
- Useful for support and debugging
- Minimal performance impact

### 7. No Migration Required

**Decision:** Leverage Active Storage's existing tables

**Rationale:**
- Active Storage handles attachments via polymorphic associations
- No schema changes needed
- Faster implementation
- Follows Rails conventions
