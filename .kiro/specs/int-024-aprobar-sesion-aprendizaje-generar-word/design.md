# Design Document - Aprobar Sesión de Aprendizaje y Generar Word

## Overview

Este diseño implementa la funcionalidad de aprobación de sesiones de aprendizaje en Aurora16, replicando el patrón existente en sílabos. La solución incluye:

1. Acción de finalización que marca la sesión como aprobada
2. Bloqueo de edición y regeneración después de la aprobación
3. Generación automática de documento Word al aprobar
4. Descarga del documento generado
5. Validación de plantillas antes de aprobar
6. Notificaciones en tiempo real vía Turbo Streams

El diseño mantiene consistencia arquitectónica con el módulo de sílabos, reutilizando patrones, servicios y componentes existentes.

## Architecture

### Component Diagram

```
┌─────────────────────────────────────────────────────────────┐
│                    Learning Session View                     │
│  ┌────────────────────────────────────────────────────────┐ │
│  │  Header Actions (Turbo Stream target)                  │ │
│  │  - Regenerate button (draft + completed)               │ │
│  │  - Finalize button (draft + completed)                 │ │
│  │  - Download Word button (finalized + document ready)   │ │
│  └────────────────────────────────────────────────────────┘ │
│  ┌────────────────────────────────────────────────────────┐ │
│  │  Status Banner (Turbo Stream target)                   │ │
│  └────────────────────────────────────────────────────────┘ │
│  ┌────────────────────────────────────────────────────────┐ │
│  │  Sections (editable only if draft)                     │ │
│  └────────────────────────────────────────────────────────┘ │
└─────────────────────────────────────────────────────────────┘
                            │
                            ▼
┌─────────────────────────────────────────────────────────────┐
│           LearningSessionsController                         │
│  - finalize (POST)                                           │
│  - download_document (GET)                                   │
│  - ensure_editable (before_action)                           │
└─────────────────────────────────────────────────────────────┘
                            │
                            ▼
┌─────────────────────────────────────────────────────────────┐
│              LearningSession Model                           │
│  - finalize! (update review_status)                          │
│  - to_document_data (serialize for Word generation)          │
│  - editable? (check draft + active course)                   │
│  - generated_document (Active Storage attachment)            │
└─────────────────────────────────────────────────────────────┘
                            │
                            ▼
┌─────────────────────────────────────────────────────────────┐
│      GenerateLearningSessionDocumentJob                      │
│  - Resolve template (Academic Program → Organization)        │
│  - Serialize data to JSON                                    │
│  - Call Python script                                        │
│  - Attach generated document                                 │
│  - Broadcast updates via Turbo Streams                       │
└─────────────────────────────────────────────────────────────┘
                            │
                            ▼
┌─────────────────────────────────────────────────────────────┐
│         LearningSessionServices::Broadcaster                 │
│  - update_header_actions                                     │
│  - toast (success/error messages)                            │
└─────────────────────────────────────────────────────────────┘
```

### State Flow Diagram

```mermaid
stateDiagram-v2
    [*] --> Draft: Create Learning Session
    Draft --> Generating: Regenerate
    Generating --> Draft: Generation Complete
    Generating --> Failed: Generation Error
    Failed --> Generating: Retry Regenerate
    Draft --> Finalized: Finalize (if completed)
    Finalized --> GeneratingDocument: Enqueue Document Job
    GeneratingDocument --> DocumentReady: Document Generated
    GeneratingDocument --> DocumentFailed: Generation Error
    DocumentReady --> [*]: Download Available

    note right of Draft
        - Editable
        - Can regenerate
        - Can finalize (if completed)
    end note

    note right of Finalized
        - Not editable
        - Cannot regenerate
        - Document generation starts
    end note

    note right of DocumentReady
        - Download button visible
        - Document attached
    end note
```

## Components and Interfaces

### 1. LearningSession Model Extensions

**New Methods:**

```ruby
# Serialize all learning session data for document generation
def to_document_data
  {
    # Organization and program info
    organization_name: organization.name,
    academic_program_name: didactic_unit.curriculum_plan.academic_program.name,
    curriculum_plan_name: didactic_unit.curriculum_plan.name,
    modular_certification_name: didactic_unit.modular_certification&.name,

    # Didactic unit info
    didactic_unit_name: didactic_unit.name,
    didactic_unit_code: didactic_unit.code,
    theoretical_credits: didactic_unit.theoretical_credits,
    practical_credits: didactic_unit.practical_credits,
    total_credits: didactic_unit.credits,
    theoretical_hours: didactic_unit.theoretical_hours,
    practical_hours: didactic_unit.practical_hours,
    total_hours: didactic_unit.total_hours,

    # Course offering info
    section_code: course_offering.section_code,
    full_code: course_offering.full_code,
    modality: I18n.t("activerecord.attributes.course_offering.modalities.#{course_offering.modality}"),
    capacity: course_offering.capacity,

    # Instructor info
    instructor_name: teaching_assignment.display_formal_name,
    instructor_email: teaching_assignment.display_work_email,
    shift: teaching_assignment.display_shift,

    # Week info
    week_number: syllabus_week.week_number,
    week_start_date: I18n.l(syllabus_week.start_date, format: :long),
    week_end_date: I18n.l(syllabus_week.end_date, format: :long),
    learning_session_title: syllabus_week.learning_session,
    capacity_indicator: syllabus_week.capacity_indicator,

    # Academic period
    academic_period_name: academic_period.name,

    # Sections content
    sections: learning_session_sections.ordered.map do |section|
      {
        type: section.section_type,
        type_label: I18n.t("activerecord.attributes.learning_session_section.section_types.#{section.section_type}"),
        content: section.content,
        position: section.position
      }
    end
  }
end
```

**Active Storage Attachment:**

```ruby
# Add to LearningSession model
has_one_attached :generated_document
```

### 2. LearningSessionsController Actions

**New Actions:**

```ruby
# POST /app/courses/:course_id/weeks/:week_id/learning_session/finalize
def finalize
  # Check if organization or academic program has a template
  academic_program = @course.didactic_unit.curriculum_plan.academic_program

  unless academic_program.syllabus_template.attached? || @course.organization.syllabus_template.attached?
    redirect_to app_course_week_learning_session_path(@course, @week),
                alert: "No se encontró una plantilla de documento. Contacta al administrador."
    return
  end

  if @learning_session.completed? && @learning_session.review_draft?
    @learning_session.finalize!

    # Enqueue job to generate Word document
    GenerateLearningSessionDocumentJob.perform_later(@learning_session.id)

    respond_to do |format|
      format.html { redirect_to app_course_week_learning_session_path(@course, @week), notice: "Sesión de aprendizaje aprobada" }
      format.turbo_stream
    end
  else
    redirect_to app_course_week_learning_session_path(@course, @week),
                alert: "No se puede aprobar la sesión en su estado actual"
  end
end

# GET /app/courses/:course_id/weeks/:week_id/learning_session/download_document
def download_document
  unless @learning_session.generated_document.attached?
    redirect_to app_course_week_learning_session_path(@course, @week),
                alert: "El documento aún no está disponible"
    return
  end

  redirect_to rails_blob_path(@learning_session.generated_document, disposition: "attachment")
end
```

**Updated before_action:**

```ruby
before_action :set_learning_session, only: [:show, :regenerate, :regenerate_section, :update_section, :finalize, :download_document]
before_action :ensure_editable, only: [:regenerate, :regenerate_section, :update_section]
```

### 3. GenerateLearningSessionDocumentJob

**New Background Job:**

```ruby
class GenerateLearningSessionDocumentJob < ApplicationJob
  queue_as :default

  def perform(learning_session_id)
    learning_session = LearningSession.find(learning_session_id)
    organization = learning_session.organization
    academic_program = learning_session.didactic_unit.curriculum_plan.academic_program
    broadcaster = LearningSessionServices::Broadcaster.new(learning_session)

    # Resolve template with priority: academic_program → organization → nil
    template = resolve_template(academic_program, organization)

    unless template
      Rails.logger.error("No template found for learning session #{learning_session_id}")
      broadcaster.toast("No se encontró plantilla para generar el documento", variant: :error)
      return
    end

    # Create temporary files
    template_file = Tempfile.new(["template", ".docx"])
    output_file = Tempfile.new(["learning_session", ".docx"])
    data_file = Tempfile.new(["data", ".json"])

    begin
      # Download template to temp file
      template_file.binmode
      template.download { |chunk| template_file.write(chunk) }
      template_file.close

      # Write data to JSON file
      data_file.write(learning_session.to_document_data.to_json)
      data_file.close

      # Call Python script
      python_script = Rails.root.join("lib", "python", "generate_learning_session_document.py")

      stdout, stderr, status = Open3.capture3(
        "python3",
        python_script.to_s,
        template_file.path,
        data_file.path,
        output_file.path
      )

      if status.success? && File.exist?(output_file.path) && File.size(output_file.path) > 0
        # Attach generated document
        learning_session.generated_document.attach(
          io: File.open(output_file.path),
          filename: "sesion_aprendizaje_#{learning_session.didactic_unit.code}_#{learning_session.course_offering.section_code}_semana_#{learning_session.week_number}.docx",
          content_type: "application/vnd.openxmlformats-officedocument.wordprocessingml.document"
        )

        # Broadcast update to show download button
        broadcaster.update_header_actions
        broadcaster.toast("Documento generado exitosamente", variant: :info)
      else
        Rails.logger.error("Failed to generate learning session document: #{stderr}")
        broadcaster.toast("Error al generar el documento", variant: :error)
      end
    ensure
      template_file.unlink
      output_file.unlink
      data_file.unlink
    end
  end

  private

  def resolve_template(academic_program, organization)
    return academic_program.syllabus_template if academic_program.syllabus_template.attached?
    return organization.syllabus_template if organization.syllabus_template.attached?
    nil
  end
end
```

### 4. LearningSessionServices::Broadcaster

**New Service:**

```ruby
module LearningSessionServices
  class Broadcaster
    def initialize(learning_session)
      @learning_session = learning_session
    end

    def update_header_actions
      Turbo::StreamsChannel.broadcast_replace_to(
        @learning_session,
        target: "learning_session_header_actions",
        partial: "app/learning_sessions/header_actions",
        locals: {
          learning_session: @learning_session,
          course: @learning_session.teaching_assignment,
          week: @learning_session.syllabus_week
        }
      )
    end

    def toast(message, variant: :info)
      Turbo::StreamsChannel.broadcast_append_to(
        @learning_session,
        target: "learning_session_toast",
        partial: "shared/toast",
        locals: { message: message, variant: variant }
      )
    end
  end
end
```

### 5. View Components

**Header Actions Partial (_header_actions.html.erb):**

```erb
<%
  section_regenerating = learning_session.learning_session_sections.exists?(status: :generating)
%>

<div id="learning_session_header_actions" class="flex items-center gap-2 sm:gap-3">
  <% if learning_session.review_finalized? %>
    <%# Download Word button - only when finalized %>
    <% if learning_session.generated_document.attached? %>
      <%= link_to download_document_app_course_week_learning_session_path(course, week),
          class: "#{button_classes(variant: :outline, size: :sm)}",
          data: { turbo: false } do %>
        <span class="text-blue-600 sm:mr-1.5">
          <%= render "shared/icons/file_word", width: 16, height: 16 %>
        </span>
        <span class="hidden sm:inline">Descargar Word</span>
      <% end %>
    <% else %>
      <button type="button"
              disabled
              class="<%= button_classes(variant: :outline, size: :sm) %> opacity-50 cursor-not-allowed">
        <span class="text-blue-600 sm:mr-1.5">
          <%= render "shared/icons/file_word", width: 16, height: 16 %>
        </span>
        <span class="hidden sm:inline">Generando documento...</span>
      </button>
    <% end %>
  <% elsif !course.finished? && learning_session.completed? && learning_session.review_draft? %>
    <%# Regenerate button first (left), then Finalize button (right) %>
    <%= button_to regenerate_app_course_week_learning_session_path(course, week),
        method: :post,
        disabled: section_regenerating,
        class: "#{button_classes(variant: :secondary, size: :sm)} #{'opacity-50 cursor-not-allowed' if section_regenerating}",
        data: { turbo_confirm: section_regenerating ? nil : "¿Estás seguro de regenerar toda la sesión?" } do %>
      <svg class="w-4 h-4 sm:mr-1.5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 4v5h.582m15.356 2A8.001 8.001 0 004.582 9m0 0H9m11 11v-5h-.581m0 0a8.003 8.003 0 01-15.357-2m15.357 2H15"></path>
      </svg>
      <span class="hidden sm:inline">Regenerar</span>
    <% end %>

    <button type="button"
            onclick="document.getElementById('finalize-learning-session-modal').showModal()"
            <%= 'disabled' if section_regenerating %>
            class="<%= button_classes(variant: :primary, size: :sm) %> <%= 'opacity-50 cursor-not-allowed' if section_regenerating %>">
      <svg class="w-4 h-4 sm:mr-1.5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7"/>
      </svg>
      <span class="hidden sm:inline">Aprobar sesión</span>
    </button>
  <% elsif !course.finished? && learning_session.editable? && learning_session.failed? %>
    <%# Only regenerate button when failed and course is active %>
    <%= button_to regenerate_app_course_week_learning_session_path(course, week),
        method: :post,
        class: button_classes(variant: :secondary, size: :sm),
        data: { turbo_confirm: "¿Estás seguro de regenerar toda la sesión?" } do %>
      <svg class="w-4 h-4 sm:mr-1.5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 4v5h.582m15.356 2A8.001 8.001 0 004.582 9m0 0H9m11 11v-5h-.581m0 0a8.003 8.003 0 01-15.357-2m15.357 2H15"></path>
      </svg>
      <span class="hidden sm:inline">Regenerar</span>
    <% end %>
  <% end %>
</div>
```

**Finalize Modal (_finalize_modal.html.erb):**

```erb
<dialog id="finalize-learning-session-modal" class="modal">
  <div class="modal-box">
    <h3 class="font-bold text-lg mb-4">Aprobar Sesión de Aprendizaje</h3>
    <p class="mb-6">
      Al aprobar esta sesión de aprendizaje:
    </p>
    <ul class="list-disc list-inside mb-6 space-y-2 text-sm text-neutral-600">
      <li>No podrás editar ni regenerar el contenido</li>
      <li>Se generará automáticamente un documento Word</li>
      <li>La sesión quedará marcada como finalizada</li>
    </ul>

    <div class="modal-action">
      <form method="dialog">
        <button class="<%= button_classes(variant: :ghost, size: :sm) %>">Cancelar</button>
      </form>
      <%= button_to finalize_app_course_week_learning_session_path(course, week),
          method: :post,
          class: button_classes(variant: :primary, size: :sm) do %>
        Aprobar sesión
      <% end %>
    </div>
  </div>
  <form method="dialog" class="modal-backdrop">
    <button>close</button>
  </form>
</dialog>
```

## Data Models

### Database Schema Changes

**Add Active Storage attachment to learning_sessions:**

No schema changes needed - Active Storage uses polymorphic associations.

**Migration for Active Storage (if not already present):**

Active Storage should already be installed. Verify with:
```bash
rails active_storage:install
```

## Error Handling

### Template Validation

**Before Finalization:**
- Check if Academic Program has syllabus_template attached
- Fallback to Organization syllabus_template
- Display error message if neither exists
- Prevent finalization action

**During Document Generation:**
- Log error if template not found
- Broadcast error toast to user
- Do not attach document

### Document Generation Failures

**Python Script Errors:**
- Capture stdout and stderr
- Log detailed error information
- Broadcast error toast to user
- Keep learning session in finalized state (don't rollback)

**File System Errors:**
- Ensure temp files are cleaned up in ensure block
- Log file system errors
- Broadcast error toast to user

### State Validation

**Finalization Preconditions:**
- Learning session must be in completed status
- Learning session must be in draft review_status
- Teaching assignment must be active
- Template must exist

**Editable Check:**
- Only draft sessions can be edited
- Only active courses can be edited
- Finalized sessions cannot be edited or regenerated

## Testing Strategy

### Unit Tests

**LearningSession Model:**
- Test `to_document_data` serialization
- Test `finalize!` method
- Test `editable?` with different states
- Test Active Storage attachment

**GenerateLearningSessionDocumentJob:**
- Test template resolution logic
- Test successful document generation
- Test error handling
- Test file cleanup

**LearningSessionServices::Broadcaster:**
- Test Turbo Stream broadcasts
- Test toast notifications

### Integration Tests

**LearningSessionsController:**
- Test finalize action with valid state
- Test finalize action with invalid state
- Test finalize action without template
- Test download_document action
- Test ensure_editable before_action

### Request Specs

**Finalization Flow:**
- POST /finalize with completed session
- POST /finalize with pending session (should fail)
- POST /finalize with finalized session (should fail)
- GET /download_document with attached document
- GET /download_document without document (should fail)

## Dependencies

### Existing Dependencies (Reused)

- **Active Storage**: For document attachment
- **Solid Queue**: For background job processing
- **Turbo Streams**: For real-time UI updates
- **Open3**: For Python script execution
- **Tempfile**: For temporary file handling

### New Dependencies

None - all dependencies already exist in the project.

## Python Script

### New Script: generate_learning_session_document.py

Similar to `generate_syllabus_document.py`, but adapted for learning session structure:

```python
#!/usr/bin/env python3
import sys
import json
from docx import Document
from docx.shared import Pt, Inches

def generate_learning_session_document(template_path, data_path, output_path):
    # Load template
    doc = Document(template_path)

    # Load data
    with open(data_path, 'r', encoding='utf-8') as f:
        data = json.load(f)

    # Replace placeholders in template
    # Implementation similar to syllabus generation
    # but with learning session specific fields

    # Save output
    doc.save(output_path)

if __name__ == "__main__":
    if len(sys.argv) != 4:
        print("Usage: generate_learning_session_document.py <template> <data> <output>")
        sys.exit(1)

    generate_learning_session_document(sys.argv[1], sys.argv[2], sys.argv[3])
```

## Routes

### New Routes

```ruby
# In config/routes.rb
namespace :app do
  resources :courses, only: [:index, :show, :new, :create, :destroy] do
    resources :weeks, only: [] do
      resource :learning_session, only: [:show, :create], controller: 'learning_sessions' do
        post :regenerate
        post :finalize  # NEW
        get :download_document  # NEW
        post 'sections/:id/regenerate', to: 'learning_sessions#regenerate_section'
        patch 'sections/:id', to: 'learning_sessions#update_section'
      end
    end
  end
end
```

## Implementation Phases

### Phase 1: Model and Job Setup
1. Add Active Storage attachment to LearningSession
2. Implement `to_document_data` method
3. Create GenerateLearningSessionDocumentJob
4. Create LearningSessionServices::Broadcaster

### Phase 2: Controller Actions
1. Add finalize action to LearningSessionsController
2. Add download_document action
3. Update before_action filters
4. Add routes

### Phase 3: View Components
1. Create header_actions partial
2. Create finalize_modal partial
3. Update show.html.erb to include new partials
4. Add toast container

### Phase 4: Python Script
1. Create generate_learning_session_document.py
2. Test with sample data
3. Handle edge cases

### Phase 5: Testing
1. Write unit tests
2. Write integration tests
3. Write request specs
4. Manual testing

## Rationale for Key Decisions

### 1. Reuse Syllabus Template for Learning Sessions

**Decision:** Use the same syllabus_template from Organization/Academic Program for learning sessions.

**Rationale:**
- Maintains consistency in document styling
- Avoids template proliferation
- Simplifies admin configuration
- Learning sessions are part of the syllabus ecosystem

### 2. Separate Python Script for Learning Sessions

**Decision:** Create a new Python script instead of reusing syllabus script.

**Rationale:**
- Learning sessions have different data structure (4 sections vs 10)
- Different document layout and formatting needs
- Easier to maintain and debug separately
- Allows for future customization

### 3. No Rollback on Document Generation Failure

**Decision:** Keep learning session in finalized state even if document generation fails.

**Rationale:**
- Finalization is a business decision, not dependent on document
- Document can be regenerated later
- Prevents confusion about session state
- Matches syllabus behavior

### 4. Turbo Streams for Real-time Updates

**Decision:** Use Turbo Streams for header actions and toast notifications.

**Rationale:**
- Consistent with existing syllabus implementation
- Provides real-time feedback without page refresh
- Better user experience
- Leverages existing infrastructure

### 5. Modal Confirmation for Finalization

**Decision:** Show modal with confirmation before finalizing.

**Rationale:**
- Finalization is irreversible
- Gives user clear understanding of consequences
- Prevents accidental finalization
- Matches syllabus UX pattern

### 6. Template Priority: Academic Program → Organization

**Decision:** Prioritize Academic Program template over Organization template.

**Rationale:**
- Allows program-specific customization
- Maintains backward compatibility with organization-level templates
- Provides flexibility for different programs
- Matches syllabus template resolution logic
