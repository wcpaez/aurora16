# Design Document

## Overview

Este documento describe el diseño para implementar la generación con IA de la sección "III. ACTIVIDADES DE EVALUACIÓN" en las sesiones de aprendizaje de Aurora16. La solución reutiliza completamente el patrón arquitectónico existente implementado en INT-020 para la secuencia didáctica, garantizando máxima consistencia y reutilización de código.

**Decisión clave de diseño**: No se creará ningún flujo nuevo ni componente adicional. Se extenderá únicamente el servicio `LearningSessionGeneratorService` para soportar la generación de la sección `evaluation_activities`, agregando un nuevo método en `SyllabusServices::Prompts` para construir el prompt específico de esta sección.

La sección de actividades de evaluación se almacenará en el modelo `LearningSessionSection` con `section_type: :evaluation_activities`, siguiendo exactamente el mismo patrón que la secuencia didáctica. El contenido será una tabla HTML estructurada con cinco columnas: INDICADOR DE LOGRO, TÉCNICAS, INSTRUMENTOS, PESO/PORCENTAJE, y MOMENTO.

## Architecture

### High-Level Flow (Reutilizado de INT-020)

```
Usuario solicita generación
         ↓
Controller (App::LearningSessionsController)
         ↓
Job (LearningSessionGenerationJob) ← Existente, sin cambios
         ↓
Service (LearningSessionGeneratorService) ← Extendido con nuevo case
         ↓
Prompts (SyllabusServices::Prompts) ← Extendido con nuevo método
         ↓
LLM (Ruby LLM via SyllabusServices::LlmClient)
         ↓
Broadcaster (LearningSessionServices::Broadcaster) ← Existente, sin cambios
         ↓
Turbo Streams → UI actualizado
```

### Data Model (Sin cambios)

No se requieren nuevas tablas ni migraciones. El modelo `LearningSessionSection` ya soporta el tipo `evaluation_activities` (enum value: 2).

**Modelo existente**:
```ruby
class LearningSessionSection < ApplicationRecord
  belongs_to :learning_session

  enum :section_type, {
    general_info: 0,
    didactic_sequence: 1,
    evaluation_activities: 2,  # ← Ya existe
    checklist: 3
  }

  enum :status, { pending: 0, generating: 1, completed: 2, error: 3 }
end
```

### Component Structure (Cambios mínimos)

```
app/
├── services/
│   ├── learning_session_generator_service.rb ← Extendido (1 nuevo case)
│   └── syllabus_services/
│       └── prompts.rb ← Extendido (1 nuevo método)
└── views/
    └── app/
        └── learning_sessions/
            └── _section.html.erb ← Extendido (1 nuevo case en switch)
```

**Nota**: No se crean nuevos controllers, jobs, broadcasters ni modelos. Todo se reutiliza.

## Components and Interfaces

### 1. LearningSessionGeneratorService Extension

**Responsabilidad**: Agregar soporte para generar la sección `evaluation_activities`.

**Cambio requerido**: Extender el método `generate_content` con un nuevo case:

```ruby
# En app/services/learning_session_generator_service.rb

def generate_content(section_type, user_context: nil, previous_content: nil)
  case section_type
  when :general_info
    ""
  when :didactic_sequence
    generate_didactic_sequence(user_context: user_context, previous_content: previous_content)
  when :evaluation_activities  # ← NUEVO
    generate_evaluation_activities(user_context: user_context, previous_content: previous_content)
  else
    "Contenido generado para #{section_type} (IA pendiente)."
  end
end

private

# ← NUEVO MÉTODO
def generate_evaluation_activities(user_context: nil, previous_content: nil)
  base_prompt = @prompts.evaluation_activities(@week)
  effective_user_context = user_context.presence || @learning_session.user_context.presence
  prompt = @prompts.with_context(
    base_prompt,
    user_context: effective_user_context,
    previous_content: previous_content
  )
  SyllabusServices::LlmClient.ask(prompt)
end
```

**Rationale**: Este es el único cambio necesario en el servicio. El resto del flujo (generación completa, regeneración por sección, manejo de errores, broadcasting) ya está implementado y funciona sin modificaciones.

### 2. SyllabusServices::Prompts Extension

**Responsabilidad**: Construir el prompt para la generación de actividades de evaluación.

**Nuevo método**:

```ruby
# En app/services/syllabus_services/prompts.rb

def evaluation_activities(week)
  <<~PROMPT
    Genera únicamente la sección III. ACTIVIDADES DE EVALUACIÓN de una sesión de aprendizaje, usando principalmente la información del sílabo.

    CONTEXTO DEL SÍLABO:
    - Programa de estudios: #{@academic_program.name}
    - Módulo formativo: #{@modular_certification.name}
    - Unidad didáctica: #{@didactic_unit.name}
    - Capacidad: #{@didactic_unit.capacity_description}
    - Tipo de capacidad: #{capacity_type_label}
    - Semana #{week.week_number}: #{week.learning_session}
    - Indicador de capacidad: #{week.capacity_indicator}
    - Indicadores de sesión: #{week.session_indicators}
    - Descripción de contenido: #{week.content_description}
    - Instrumento de evaluación sugerido: #{week.evaluation_instrument}

    INDICADORES DE LOGRO DE LA UNIDAD:
    #{indicators_with_contents}

    INSTRUCCIONES:
    - Devuelve solo una tabla HTML simple.
    - La tabla debe tener exactamente estas 5 columnas:
       1. INDICADOR DE LOGRO
       2. TÉCNICAS
       3. INSTRUMENTOS
       4. PESO/PORCENTAJE
       5. MOMENTO
    - Genera entre 2 y 5 actividades de evaluación.
    - Los indicadores de logro deben estar alineados con los indicadores de sesión y capacidad del sílabo.
    - Las técnicas deben ser pedagógicamente apropiadas: observación, prueba escrita, exposición oral, demostración práctica, portafolio, proyecto, etc.
    - Los instrumentos deben ser específicos y alineados con las técnicas: lista de cotejo, rúbrica, examen escrito, guía de observación, formulario de autoevaluación, etc.
    - Los porcentajes deben sumar 100% en total.
    - Los momentos deben ser: INICIO, PROCESO, o CIERRE (distribuidos según el tipo de evaluación).
    - Usa tono pedagógico, claro y operativo.
    - Basa la respuesta principalmente en los indicadores de logro, capacidades y contenidos del sílabo.
    - No agregues texto fuera de la tabla.
    - Usa clases de Tailwind CSS para el estilo: border border-neutral-300, px-3 py-2, bg-neutral-100 para encabezados.

    FORMATO DE SALIDA (HTML):
    <table class="w-full border-collapse border border-neutral-300">
      <thead>
        <tr>
          <th class="border border-neutral-300 px-3 py-2 bg-neutral-100 font-bold">INDICADOR DE LOGRO</th>
          <th class="border border-neutral-300 px-3 py-2 bg-neutral-100 font-bold">TÉCNICAS</th>
          <th class="border border-neutral-300 px-3 py-2 bg-neutral-100 font-bold">INSTRUMENTOS</th>
          <th class="border border-neutral-300 px-3 py-2 bg-neutral-100 font-bold">PESO/PORCENTAJE</th>
          <th class="border border-neutral-300 px-3 py-2 bg-neutral-100 font-bold">MOMENTO</th>
        </tr>
      </thead>
      <tbody>
        <tr>
          <td class="border border-neutral-300 px-3 py-2">...</td>
          <td class="border border-neutral-300 px-3 py-2">...</td>
          <td class="border border-neutral-300 px-3 py-2">...</td>
          <td class="border border-neutral-300 px-3 py-2">...</td>
          <td class="border border-neutral-300 px-3 py-2">...</td>
        </tr>
        <!-- 2 a 5 filas más -->
      </tbody>
    </table>

    Genera ÚNICAMENTE la tabla HTML, sin texto adicional.
  PROMPT
end
```

**Rationale**: El prompt sigue exactamente la misma estructura que `didactic_sequence`, pero adaptado para generar una tabla de evaluación con 5 columnas. Incluye el mismo contexto del sílabo y usa las mismas instrucciones de formato HTML con Tailwind CSS.

### 3. View Extension

**Responsabilidad**: Renderizar la sección de actividades de evaluación en la vista.

**Cambio requerido**: Extender el partial `_section.html.erb` para manejar el nuevo tipo:

```erb
<!-- En app/views/app/learning_sessions/_section.html.erb -->

<% case section.section_type %>
<% when "general_info" %>
  <%= render "app/learning_sessions/general_info_section", week: week, learning_session: learning_session %>

<% when "didactic_sequence" %>
  <%= render "app/learning_sessions/didactic_sequence_section",
             section: section,
             week: week,
             learning_session: learning_session %>

<% when "evaluation_activities" %>  <%# ← NUEVO %>
  <%= render "app/learning_sessions/evaluation_activities_section",
             section: section,
             week: week,
             learning_session: learning_session %>

<% when "checklist" %>
  <%= render "app/learning_sessions/checklist_section",
             section: section,
             week: week,
             learning_session: learning_session %>
<% end %>
```

**Nuevo partial**: `_evaluation_activities_section.html.erb`

```erb
<!-- En app/views/app/learning_sessions/_evaluation_activities_section.html.erb -->

<div class="<%= card_classes(padding: :md) %>">
  <div class="flex items-center justify-between mb-4">
    <h2 class="text-lg font-semibold text-neutral-900">
      III. ACTIVIDADES DE EVALUACIÓN
    </h2>

    <% if learning_session.editable? %>
      <div class="flex gap-2">
        <% if section.pending? || section.content.blank? %>
          <%= button_to "Generar con IA",
                        generate_section_app_course_week_learning_session_path(
                          learning_session.teaching_assignment,
                          week,
                          section_type: :evaluation_activities
                        ),
                        method: :post,
                        class: button_classes(variant: :ai, size: :sm) %>
        <% else %>
          <%= link_to "Regenerar",
                      regenerate_section_app_course_week_learning_session_path(
                        learning_session.teaching_assignment,
                        week,
                        section_id: section.id
                      ),
                      data: { turbo_frame: "regeneration_modal" },
                      class: button_classes(variant: :outline, size: :sm) %>
        <% end %>
      </div>
    <% end %>
  </div>

  <% if section.generating? %>
    <div class="flex items-center gap-3 text-ai-600">
      <svg class="animate-spin h-5 w-5" xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24">
        <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
        <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
      </svg>
      <span class="text-sm font-medium">Generando actividades de evaluación...</span>
    </div>

  <% elsif section.error? %>
    <div class="<%= badge_classes(variant: :error) %> inline-flex items-center gap-2">
      <svg class="h-4 w-4" fill="currentColor" viewBox="0 0 20 20">
        <path fill-rule="evenodd" d="M10 18a8 8 0 100-16 8 8 0 000 16zM8.707 7.293a1 1 0 00-1.414 1.414L8.586 10l-1.293 1.293a1 1 0 101.414 1.414L10 11.414l1.293 1.293a1 1 0 001.414-1.414L11.414 10l1.293-1.293a1 1 0 00-1.414-1.414L10 8.586 8.707 7.293z" clip-rule="evenodd"/>
      </svg>
      <span>Error al generar: <%= section.error_message %></span>
    </div>

  <% elsif section.content.present? %>
    <div class="overflow-x-auto">
      <%= section.content.html_safe %>
    </div>

    <% if section.generated_at.present? %>
      <p class="text-xs text-neutral-500 mt-3">
        Generado el <%= I18n.l(section.generated_at, format: :long) %>
      </p>
    <% end %>

  <% else %>
    <p class="text-neutral-500 text-sm">
      Esta sección aún no ha sido generada. Haz clic en "Generar con IA" para crear las actividades de evaluación.
    </p>
  <% end %>
</div>
```

**Rationale**: El partial sigue exactamente la misma estructura que `_didactic_sequence_section.html.erb`, con los mismos estados (pending, generating, error, completed) y el mismo manejo de botones de generación/regeneración.

## Data Models

### LearningSessionSection (Sin cambios)

El modelo ya existe y soporta el tipo `evaluation_activities`. No se requieren cambios ni migraciones.

```ruby
class LearningSessionSection < ApplicationRecord
  belongs_to :learning_session

  enum :section_type, {
    general_info: 0,
    didactic_sequence: 1,
    evaluation_activities: 2,  # ← Ya soportado
    checklist: 3
  }

  enum :status, { pending: 0, generating: 1, completed: 2, error: 3 }

  validates :section_type, uniqueness: { scope: :learning_session_id }
  validates :position, presence: true

  scope :ordered, -> { order(:position) }
end
```

### SyllabusWeek (Sin cambios)

El modelo ya contiene todos los campos necesarios para el contexto del prompt:
- `capacity_indicator`
- `session_indicators`
- `content_description`
- `evaluation_instrument`

No se requieren cambios.

## Error Handling

### Error Scenarios (Reutilizados de INT-020)

1. **LLM API Failure**:
   - Capturado en `LearningSessionGeneratorService`
   - Section marcada como `:error` con `mark_as_error!(e.message)`
   - Broadcast automático vía `Broadcaster.section_update(section)`
   - Log en Sentry (ya implementado)

2. **Invalid Section**:
   - Validado en controller antes de enqueue job
   - Retornar 404 si section no existe
   - Retornar 403 si learning session no es editable

3. **Timeout**:
   - Job retry con backoff exponencial (ya configurado en Solid Queue)
   - Después de 3 intentos, section marcada como error
   - Notificación al usuario vía Turbo Streams

**No se requieren cambios en el manejo de errores**. Todo está implementado y funciona para cualquier tipo de sección.

## Testing Strategy

### Unit Tests

1. **SyllabusServices::Prompts#evaluation_activities**:
   - Test prompt includes all required context (week data, indicators, capacity)
   - Test prompt format and structure
   - Test with different week data scenarios
   - Test with different capacity types (technical vs employability)

```ruby
# spec/services/syllabus_services/prompts_spec.rb

describe "#evaluation_activities" do
  let(:syllabus) { create(:syllabus) }
  let(:week) { create(:syllabus_week, syllabus: syllabus) }
  let(:prompts) { described_class.new(syllabus) }

  it "includes week context" do
    prompt = prompts.evaluation_activities(week)
    expect(prompt).to include(week.learning_session)
    expect(prompt).to include(week.capacity_indicator)
    expect(prompt).to include(week.session_indicators)
  end

  it "includes evaluation instrument" do
    prompt = prompts.evaluation_activities(week)
    expect(prompt).to include(week.evaluation_instrument)
  end

  it "includes table structure instructions" do
    prompt = prompts.evaluation_activities(week)
    expect(prompt).to include("INDICADOR DE LOGRO")
    expect(prompt).to include("TÉCNICAS")
    expect(prompt).to include("INSTRUMENTOS")
    expect(prompt).to include("PESO/PORCENTAJE")
    expect(prompt).to include("MOMENTO")
  end
end
```

2. **LearningSessionGeneratorService#generate_evaluation_activities**:
   - Test successful generation
   - Test with user_context
   - Test with previous_content (regeneration)
   - Test error handling

```ruby
# spec/services/learning_session_generator_service_spec.rb

describe "#generate_evaluation_activities" do
  let(:learning_session) { create(:learning_session) }
  let(:service) { described_class.new(learning_session) }

  it "generates evaluation activities content" do
    allow(SyllabusServices::LlmClient).to receive(:ask).and_return("<table>...</table>")

    result = service.send(:generate_evaluation_activities)

    expect(result).to include("<table>")
  end

  it "includes user context in prompt" do
    user_context = "Enfócate en evaluación formativa"
    allow(SyllabusServices::LlmClient).to receive(:ask) do |prompt|
      expect(prompt).to include(user_context)
      "<table>...</table>"
    end

    service.send(:generate_evaluation_activities, user_context: user_context)
  end
end
```

### Integration Tests

1. **LearningSessionGeneratorService Integration**:
   - Test full generation flow includes evaluation_activities
   - Test regeneration of evaluation_activities section
   - Test section status updates
   - Test broadcasting

```ruby
# spec/services/learning_session_generator_service_spec.rb

describe "full generation flow" do
  it "generates all sections including evaluation_activities" do
    learning_session = create(:learning_session)
    service = described_class.new(learning_session)

    allow(SyllabusServices::LlmClient).to receive(:ask).and_return("<table>...</table>")

    service.generate

    eval_section = learning_session.learning_session_sections.find_by(section_type: :evaluation_activities)
    expect(eval_section).to be_completed
    expect(eval_section.content).to include("<table>")
  end
end
```

### Request Specs

```ruby
# spec/requests/app/learning_sessions_spec.rb

describe "POST /app/courses/:course_id/weeks/:week_id/learning_session/generate_section" do
  let(:user) { create(:user) }
  let(:teaching_assignment) { create(:teaching_assignment, user: user) }
  let(:learning_session) { create(:learning_session, syllabus_week: create(:syllabus_week, syllabus: teaching_assignment.syllabus)) }
  let(:section) { learning_session.learning_session_sections.find_by(section_type: :evaluation_activities) }

  before { sign_in user }

  it "generates evaluation activities section" do
    expect {
      post generate_section_app_course_week_learning_session_path(
        teaching_assignment,
        learning_session.syllabus_week,
        section_type: :evaluation_activities
      )
    }.to have_enqueued_job(LearningSessionGenerationJob)
  end
end
```

## Dependencies

### Existing Dependencies (Reused)

- **Ruby LLM**: Para integración con modelos de lenguaje (via `SyllabusServices::LlmClient`)
- **Turbo Rails**: Para actualizaciones en tiempo real
- **Solid Queue**: Para procesamiento asíncrono
- **Sentry**: Para tracking de errores

### No New Dependencies Required

La implementación reutiliza completamente la infraestructura existente. No se requieren nuevas gems ni servicios externos.

## Implementation Phases

### Phase 1: Service Layer Extension
- Extender `LearningSessionGeneratorService#generate_content` con nuevo case
- Agregar método `generate_evaluation_activities`
- Tests unitarios del nuevo método

### Phase 2: Prompts Extension
- Agregar método `SyllabusServices::Prompts#evaluation_activities`
- Tests unitarios del prompt

### Phase 3: View Layer
- Crear partial `_evaluation_activities_section.html.erb`
- Extender `_section.html.erb` con nuevo case
- Styling con Design System

### Phase 4: Integration Testing
- Tests de integración del flujo completo
- Tests de regeneración con comentarios
- Validación de Turbo Streams

## Rationale for Key Decisions

### 1. Reutilizar Patrón Completo de INT-020

**Decisión**: No crear ningún componente nuevo. Solo extender servicios existentes.

**Rationale**:
- Máxima consistencia en la experiencia del usuario
- Reutilización de código probado y estable (jobs, broadcaster, controller actions)
- Cero complejidad adicional de mantenimiento
- Facilita futuras extensiones (sección IV: checklist)
- Evita duplicación de lógica de generación con IA
- Reduce tiempo de implementación (solo 2 métodos nuevos)

### 2. Tabla HTML de 5 Columnas

**Decisión**: Generar tabla HTML con estructura fija de 5 columnas.

**Rationale**:
- Formato visual claro y estructurado para evaluación
- Fácil de renderizar en la vista
- Permite styling consistente con Tailwind CSS
- Alineado con estándares pedagógicos de evaluación
- Consistente con la tabla de secuencia didáctica (4 columnas)
- Editable como HTML si el usuario lo requiere en el futuro

### 3. Prompt Basado en Contexto del Sílabo

**Decisión**: Usar exactamente el mismo contexto que secuencia didáctica.

**Rationale**:
- Los indicadores de logro son la base de la evaluación
- El campo `evaluation_instrument` del sílabo ya sugiere instrumentos
- Mantiene coherencia entre planificación (sílabo) y evaluación (sesión)
- Facilita la alineación constructiva (objetivos → actividades → evaluación)
- Reutiliza métodos helper existentes (`indicators_with_contents`, `capacity_type_label`)

### 4. Entre 2 y 5 Actividades de Evaluación

**Decisión**: Instruir al LLM para generar entre 2 y 5 actividades.

**Rationale**:
- Rango pedagógicamente apropiado para una sesión de 2-4 horas
- Evita sobrecarga de evaluación (más de 5 sería excesivo)
- Evita evaluación insuficiente (menos de 2 sería limitado)
- Permite cubrir diferentes momentos (inicio, proceso, cierre)
- Permite distribuir porcentajes de forma realista

### 5. Porcentajes que Suman 100%

**Decisión**: Instruir al LLM para que los porcentajes sumen 100%.

**Rationale**:
- Claridad en la ponderación de la evaluación
- Facilita el cálculo de calificaciones
- Estándar pedagógico en evaluación
- Permite al docente entender la importancia relativa de cada actividad

### 6. Momentos: INICIO, PROCESO, CIERRE

**Decisión**: Usar los mismos momentos que la secuencia didáctica.

**Rationale**:
- Consistencia con la estructura pedagógica de la sesión
- Alineación con la secuencia didáctica (evaluación en cada momento)
- Facilita la evaluación formativa (proceso) y sumativa (cierre)
- Permite evaluación diagnóstica (inicio)
- Estándar en planificación de sesiones de aprendizaje

### 7. No Crear Modelo Separado

**Decisión**: Usar `LearningSessionSection` existente.

**Rationale**:
- El modelo ya soporta el tipo `evaluation_activities`
- Evita duplicación de datos y lógica
- Simplifica relaciones y queries
- Mantiene consistencia con el modelo actual
- Reduce complejidad de migraciones
- Facilita la navegación entre secciones

### 8. Regeneración con Comentarios

**Decisión**: Soportar regeneración con contexto del usuario (ya implementado).

**Rationale**:
- Permite ajustes iterativos del contenido de evaluación
- Empodera al docente para personalizar instrumentos y técnicas
- Consistente con el patrón de secuencia didáctica
- Mejora la calidad del contenido generado
- No requiere implementación adicional (ya existe en el servicio)

## Security Considerations

1. **Authorization**: Solo el docente propietario del curso puede generar/regenerar (ya implementado)
2. **Editable Check**: Solo learning sessions en estado `draft` permiten generación (ya implementado)
3. **Input Sanitization**: Sanitizar `user_context` antes de enviar al LLM (ya implementado)
4. **HTML Safety**: Usar `html_safe` solo después de validar el HTML generado (ya implementado)
5. **Rate Limiting**: Considerar rate limiting para evitar abuso de generación con IA (ya considerado en INT-020)

**No se requieren cambios de seguridad**. Todo está implementado.

## Performance Considerations

1. **Async Processing**: Generación en background para no bloquear UI (ya implementado)
2. **Turbo Streams**: Updates eficientes sin recargar página completa (ya implementado)
3. **Caching**: Considerar cachear prompts base si son costosos de construir (ya considerado)
4. **Database Indexes**: Índices existentes en `learning_session_sections` son suficientes
5. **LLM Timeout**: Timeout configurado en `SyllabusServices::LlmClient` (ya implementado)

**No se requieren cambios de performance**. La infraestructura existente es suficiente.

## Future Extensions

Esta implementación deja el camino preparado para:

1. **Sección IV. LISTA DE COTEJO**: Seguir el mismo patrón (agregar 1 método en prompts, 1 case en servicio, 1 partial)
2. **Edición Manual de Actividades**: Permitir edición del HTML generado (futuro)
3. **Versionado de Evaluaciones**: Guardar historial de regeneraciones (futuro)
4. **Templates de Evaluación**: Permitir templates personalizados por organización (futuro)
5. **Export de Sesión**: Exportar sesión completa a Word/PDF incluyendo evaluación (futuro)
6. **Análisis de Alineación**: Validar alineación entre indicadores, actividades y evaluación (futuro)

## Summary of Changes

**Archivos a modificar**:
1. `app/services/learning_session_generator_service.rb`: Agregar 1 case y 1 método privado
2. `app/services/syllabus_services/prompts.rb`: Agregar 1 método público
3. `app/views/app/learning_sessions/_section.html.erb`: Agregar 1 case en switch

**Archivos a crear**:
1. `app/views/app/learning_sessions/_evaluation_activities_section.html.erb`: Nuevo partial

**Total de cambios**: 3 archivos modificados, 1 archivo creado, ~150 líneas de código.

**Complejidad**: Mínima. Solo extensión de patrones existentes.
