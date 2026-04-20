# Design Document

## Overview

Este documento describe el diseño para implementar la generación con IA de la sección "IV. LISTA DE COTEJO" en las sesiones de aprendizaje de Aurora16. La solución reutiliza completamente el patrón arquitectónico existente implementado en INT-020 (secuencia didáctica) e INT-021 (actividades de evaluación), garantizando máxima consistencia y reutilización de código.

**Decisión clave de diseño**: No se creará ningún flujo nuevo ni componente adicional. Se extenderá únicamente el servicio `LearningSessionGeneratorService` para soportar la generación de la sección `checklist`, agregando un nuevo método en `SyllabusServices::Prompts` para construir el prompt específico de esta sección.

La sección de lista de cotejo se almacenará en el modelo `LearningSessionSection` con `section_type: :checklist`, siguiendo exactamente el mismo patrón que las secciones anteriores. El contenido será una tabla HTML estructurada con tres columnas: CRITERIOS DE EVALUACIÓN, SÍ, y NO.

## Architecture

### High-Level Flow (Reutilizado de INT-020 e INT-021)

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

No se requieren nuevas tablas ni migraciones. El modelo `LearningSessionSection` ya soporta el tipo `checklist` (enum value: 3).

**Modelo existente**:
```ruby
class LearningSessionSection < ApplicationRecord
  belongs_to :learning_session

  enum :section_type, {
    general_info: 0,
    didactic_sequence: 1,
    evaluation_activities: 2,
    checklist: 3  # ← Ya existe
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

**Responsabilidad**: Agregar soporte para generar la sección `checklist`.

**Cambio requerido**: Extender el método `generate_content` con un nuevo case:

```ruby
# En app/services/learning_session_generator_service.rb

def generate_content(section_type, user_context: nil, previous_content: nil)
  case section_type
  when :general_info
    ""
  when :didactic_sequence
    generate_didactic_sequence(user_context: user_context, previous_content: previous_content)
  when :evaluation_activities
    generate_evaluation_activities(user_context: user_context, previous_content: previous_content)
  when :checklist  # ← NUEVO
    generate_checklist(user_context: user_context, previous_content: previous_content)
  else
    "Contenido generado para #{section_type} (IA pendiente)."
  end
end

private

# ← NUEVO MÉTODO
def generate_checklist(user_context: nil, previous_content: nil)
  # Obtener las secciones previas para contexto
  didactic_sequence_section = @learning_session.learning_session_sections.find_by(section_type: :didactic_sequence)
  evaluation_activities_section = @learning_session.learning_session_sections.find_by(section_type: :evaluation_activities)

  base_prompt = @prompts.checklist(
    @week,
    didactic_sequence_content: didactic_sequence_section&.content,
    evaluation_activities_content: evaluation_activities_section&.content
  )

  effective_user_context = user_context.presence || @learning_session.user_context.presence
  prompt = @prompts.with_context(
    base_prompt,
    user_context: effective_user_context,
    previous_content: previous_content
  )

  SyllabusServices::LlmClient.ask(prompt)
end
```

**Rationale**: Este es el único cambio necesario en el servicio. El método incluye el contexto de las secciones previas (secuencia didáctica y actividades de evaluación) para garantizar coherencia. El resto del flujo (generación completa, regeneración por sección, manejo de errores, broadcasting) ya está implementado y funciona sin modificaciones.

### 2. SyllabusServices::Prompts Extension

**Responsabilidad**: Construir el prompt para la generación de lista de cotejo.

**Nuevo método**:

```ruby
# En app/services/syllabus_services/prompts.rb

def checklist(week, didactic_sequence_content: nil, evaluation_activities_content: nil)
  <<~PROMPT
    Genera únicamente la sección IV. LISTA DE COTEJO de una sesión de aprendizaje, usando principalmente la información del sílabo y las secciones ya generadas.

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

    INDICADORES DE LOGRO DE LA UNIDAD:
    #{indicators_with_contents}

    #{previous_sections_context(didactic_sequence_content, evaluation_activities_content)}

    INSTRUCCIONES:
    - Devuelve solo una tabla HTML simple.
    - La tabla debe tener exactamente estas 3 columnas:
       1. CRITERIOS DE EVALUACIÓN
       2. SÍ
       3. NO
    - Genera entre 5 y 12 criterios de evaluación.
    - Los criterios deben ser observables, verificables, concretos y medibles.
    - Los criterios deben estar alineados con los indicadores de logro del sílabo.
    - Los criterios deben ser coherentes con las actividades de evaluación ya generadas.
    - Los criterios deben evaluar lo que se enseñó en la secuencia didáctica.
    - Usa verbos de acción observables: identifica, explica, demuestra, aplica, elabora, resuelve, etc.
    - Evita términos ambiguos o subjetivos: "bien", "adecuadamente", "correctamente".
    - Cada criterio debe describir un comportamiento o producto específico.
    - Cada criterio debe poder verificarse con una respuesta binaria (SÍ o NO).
    - Las columnas SÍ y NO deben estar vacías (para marcar manualmente).
    - Usa tono pedagógico, claro y operativo.
    - No agregues texto fuera de la tabla.
    - Usa clases de Tailwind CSS para el estilo: border border-neutral-300, px-3 py-2, bg-neutral-100 para encabezados.

    FORMATO DE SALIDA (HTML):
    <table class="w-full border-collapse border border-neutral-300">
      <thead>
        <tr>
          <th class="border border-neutral-300 px-3 py-2 bg-neutral-100 font-bold">CRITERIOS DE EVALUACIÓN</th>
          <th class="border border-neutral-300 px-3 py-2 bg-neutral-100 font-bold text-center w-20">SÍ</th>
          <th class="border border-neutral-300 px-3 py-2 bg-neutral-100 font-bold text-center w-20">NO</th>
        </tr>
      </thead>
      <tbody>
        <tr>
          <td class="border border-neutral-300 px-3 py-2">Criterio observable y verificable</td>
          <td class="border border-neutral-300 px-3 py-2"></td>
          <td class="border border-neutral-300 px-3 py-2"></td>
        </tr>
        <!-- 5 a 12 filas más -->
      </tbody>
    </table>

    Genera ÚNICAMENTE la tabla HTML, sin texto adicional.
  PROMPT
end

private

def previous_sections_context(didactic_sequence_content, evaluation_activities_content)
  context = ""

  if didactic_sequence_content.present?
    context += <<~CONTEXT

      SECUENCIA DIDÁCTICA YA GENERADA:
      #{didactic_sequence_content}

      (Los criterios deben evaluar lo que se enseñó en esta secuencia)
    CONTEXT
  end

  if evaluation_activities_content.present?
    context += <<~CONTEXT

      ACTIVIDADES DE EVALUACIÓN YA GENERADAS:
      #{evaluation_activities_content}

      (Los criterios deben ser coherentes con estas actividades de evaluación)
    CONTEXT
  end

  context
end
```

**Rationale**: El prompt sigue exactamente la misma estructura que `didactic_sequence` y `evaluation_activities`, pero adaptado para generar una tabla de lista de cotejo con 3 columnas. Incluye el mismo contexto del sílabo y agrega el contexto de las secciones previas para garantizar coherencia pedagógica. Las instrucciones enfatizan criterios observables y verificables.

### 3. View Extension

**Responsabilidad**: Renderizar la sección de lista de cotejo en la vista.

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

<% when "evaluation_activities" %>
  <%= render "app/learning_sessions/evaluation_activities_section",
             section: section,
             week: week,
             learning_session: learning_session %>

<% when "checklist" %>  <%# ← NUEVO %>
  <%= render "app/learning_sessions/checklist_section",
             section: section,
             week: week,
             learning_session: learning_session %>
<% end %>
```

**Nuevo partial**: `_checklist_section.html.erb`

```erb
<!-- En app/views/app/learning_sessions/_checklist_section.html.erb -->

<div class="<%= card_classes(padding: :md) %>">
  <div class="flex items-center justify-between mb-4">
    <h2 class="text-lg font-semibold text-neutral-900">
      IV. LISTA DE COTEJO
    </h2>

    <% if learning_session.editable? %>
      <div class="flex gap-2">
        <% if section.pending? || section.content.blank? %>
          <%= button_to "Generar con IA",
                        generate_section_app_course_week_learning_session_path(
                          learning_session.teaching_assignment,
                          week,
                          section_type: :checklist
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
      <span class="text-sm font-medium">Generando lista de cotejo...</span>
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
      Esta sección aún no ha sido generada. Haz clic en "Generar con IA" para crear la lista de cotejo.
    </p>
  <% end %>
</div>
```

**Rationale**: El partial sigue exactamente la misma estructura que `_didactic_sequence_section.html.erb` y `_evaluation_activities_section.html.erb`, con los mismos estados (pending, generating, error, completed) y el mismo manejo de botones de generación/regeneración.

## Data Models

### LearningSessionSection (Sin cambios)

El modelo ya existe y soporta el tipo `checklist`. No se requieren cambios ni migraciones.

```ruby
class LearningSessionSection < ApplicationRecord
  belongs_to :learning_session

  enum :section_type, {
    general_info: 0,
    didactic_sequence: 1,
    evaluation_activities: 2,
    checklist: 3  # ← Ya soportado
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

No se requieren cambios.

## Error Handling

### Error Scenarios (Reutilizados de INT-020 e INT-021)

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

4. **Missing Previous Sections**:
   - El prompt funciona incluso si las secciones previas no existen
   - Se basa principalmente en el contexto del sílabo
   - Las secciones previas son contexto adicional, no requerido

**No se requieren cambios en el manejo de errores**. Todo está implementado y funciona para cualquier tipo de sección.

## Testing Strategy

### Unit Tests

1. **SyllabusServices::Prompts#checklist**:
   - Test prompt includes all required context (week data, indicators, capacity)
   - Test prompt includes previous sections context when available
   - Test prompt format and structure
   - Test with different week data scenarios
   - Test with and without previous sections

2. **LearningSessionGeneratorService#generate_checklist**:
   - Test successful generation
   - Test with user_context
   - Test with previous_content (regeneration)
   - Test error handling
   - Test with missing previous sections

### Integration Tests

1. **LearningSessionGeneratorService Integration**:
   - Test full generation flow includes checklist
   - Test regeneration of checklist section
   - Test section status updates
   - Test broadcasting
   - Test coherence with previous sections

### Request Specs

1. **POST /app/courses/:course_id/weeks/:week_id/learning_session/generate_section**:
   - Test generates checklist section
   - Test enqueues job correctly
   - Test authorization
   - Test editable check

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
- Agregar método `generate_checklist`
- Tests unitarios del nuevo método

### Phase 2: Prompts Extension
- Agregar método `SyllabusServices::Prompts#checklist`
- Agregar método helper `previous_sections_context`
- Tests unitarios del prompt

### Phase 3: View Layer
- Crear partial `_checklist_section.html.erb`
- Extender `_section.html.erb` con nuevo case
- Styling con Design System

### Phase 4: Integration Testing
- Tests de integración del flujo completo
- Tests de regeneración con comentarios
- Validación de Turbo Streams
- Tests de coherencia con secciones previas

## Rationale for Key Decisions

### 1. Reutilizar Patrón Completo de INT-020 e INT-021

**Decisión**: No crear ningún componente nuevo. Solo extender servicios existentes.

**Rationale**:
- Máxima consistencia en la experiencia del usuario
- Reutilización de código probado y estable (jobs, broadcaster, controller actions)
- Cero complejidad adicional de mantenimiento
- Evita duplicación de lógica de generación con IA
- Reduce tiempo de implementación (solo 2 métodos nuevos)
- Completa el patrón de las 4 secciones de la sesión de aprendizaje

### 2. Tabla HTML de 3 Columnas

**Decisión**: Generar tabla HTML con estructura fija de 3 columnas (CRITERIOS, SÍ, NO).

**Rationale**:
- Formato estándar de lista de cotejo en educación
- Fácil de usar para el docente (marcar SÍ o NO)
- Fácil de renderizar en la vista
- Permite styling consistente con Tailwind CSS
- Consistente con las tablas de otras secciones
- Columnas SÍ y NO vacías para marcar manualmente

### 3. Incluir Contexto de Secciones Previas

**Decisión**: Pasar el contenido de secuencia didáctica y actividades de evaluación al prompt.

**Rationale**:
- Garantiza coherencia pedagógica entre secciones
- Los criterios evalúan lo que se enseñó (secuencia didáctica)
- Los criterios son coherentes con las actividades de evaluación
- Mantiene alineación constructiva (objetivos → actividades → evaluación)
- Mejora la calidad del contenido generado
- Evita criterios que contradigan otras secciones

### 4. Entre 5 y 12 Criterios de Evaluación

**Decisión**: Instruir al LLM para generar entre 5 y 12 criterios.

**Rationale**:
- Rango pedagógicamente apropiado para una lista de cotejo
- Evita listas muy cortas (menos de 5 sería insuficiente)
- Evita listas muy largas (más de 12 sería abrumador)
- Permite cubrir los indicadores de logro principales
- Facilita la evaluación práctica en el aula

### 5. Criterios Observables y Verificables

**Decisión**: Enfatizar en el prompt que los criterios deben ser observables y verificables.

**Rationale**:
- Característica fundamental de una lista de cotejo
- Permite evaluación objetiva (SÍ o NO)
- Evita ambigüedad en la evaluación
- Facilita la retroalimentación al estudiante
- Estándar pedagógico en instrumentos de evaluación

### 6. Usar Verbos de Acción Observables

**Decisión**: Instruir al LLM para usar verbos como identifica, explica, demuestra, aplica, elabora, resuelve.

**Rationale**:
- Verbos observables permiten verificación objetiva
- Evita verbos ambiguos como "comprende", "sabe", "entiende"
- Alineado con taxonomía de Bloom
- Facilita la evaluación práctica
- Estándar en diseño de instrumentos de evaluación

### 7. Columnas SÍ y NO Vacías

**Decisión**: Generar las columnas SÍ y NO como celdas vacías.

**Rationale**:
- Permite al docente marcar manualmente durante la evaluación
- Formato estándar de lista de cotejo impresa
- Facilita el uso práctico del instrumento
- No requiere funcionalidad interactiva adicional
- Puede imprimirse y usarse en papel

### 8. Prompt Basado en Contexto del Sílabo + Secciones Previas

**Decisión**: Usar contexto del sílabo como base principal y secciones previas como contexto adicional.

**Rationale**:
- Los indicadores de logro son la base de la evaluación
- Las secciones previas garantizan coherencia pedagógica
- Mantiene alineación con la planificación del sílabo
- Facilita la alineación constructiva
- Reutiliza métodos helper existentes (`indicators_with_contents`, `capacity_type_label`)

### 9. Regeneración con Comentarios

**Decisión**: Soportar regeneración con contexto del usuario (ya implementado).

**Rationale**:
- Permite ajustes iterativos de los criterios de evaluación
- Empodera al docente para personalizar el instrumento
- Consistente con el patrón de otras secciones
- Mejora la calidad del contenido generado
- No requiere implementación adicional (ya existe en el servicio)

### 10. No Crear Modelo Separado

**Decisión**: Usar `LearningSessionSection` existente.

**Rationale**:
- El modelo ya soporta el tipo `checklist`
- Evita duplicación de datos y lógica
- Simplifica relaciones y queries
- Mantiene consistencia con el modelo actual
- Reduce complejidad de migraciones
- Facilita la navegación entre secciones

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
6. **Previous Sections Query**: Query eficiente usando `find_by` con índices existentes

**No se requieren cambios de performance**. La infraestructura existente es suficiente.

## Future Extensions

Esta implementación completa el conjunto de secciones generadas con IA para las sesiones de aprendizaje. Posibles extensiones futuras:

1. **Edición Manual de Criterios**: Permitir edición del HTML generado (futuro)
2. **Versionado de Listas**: Guardar historial de regeneraciones (futuro)
3. **Templates de Listas de Cotejo**: Permitir templates personalizados por organización (futuro)
4. **Export de Sesión**: Exportar sesión completa a Word/PDF incluyendo lista de cotejo (futuro)
5. **Análisis de Alineación**: Validar alineación entre indicadores, actividades, evaluación y lista de cotejo (futuro)
6. **Rúbricas**: Generar rúbricas como alternativa a listas de cotejo (futuro)
7. **Escalas de Valoración**: Generar escalas de valoración con niveles de logro (futuro)

## Summary of Changes

**Archivos a modificar**:
1. `app/services/learning_session_generator_service.rb`: Agregar 1 case y 1 método privado
2. `app/services/syllabus_services/prompts.rb`: Agregar 1 método público y 1 método privado helper
3. `app/views/app/learning_sessions/_section.html.erb`: Agregar 1 case en switch

**Archivos a crear**:
1. `app/views/app/learning_sessions/_checklist_section.html.erb`: Nuevo partial

**Total de cambios**: 3 archivos modificados, 1 archivo creado, ~180 líneas de código.

**Complejidad**: Mínima. Solo extensión de patrones existentes con contexto adicional de secciones previas.
