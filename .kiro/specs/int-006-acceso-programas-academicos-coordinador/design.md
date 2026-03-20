# Design Document

## Overview

Esta funcionalidad agrega la visualización del programa académico coordinado en el dashboard del namespace coordinador. La implementación aprovecha la relación existente entre `User` y `AcademicProgram` (a través de `coordinated_program`) y los métodos helper ya disponibles en el modelo `User`.

**Decisiones clave:**
- Utilizar la asociación `has_one :coordinated_program` ya existente en el modelo User
- Aprovechar los métodos helper `has_coordinated_program?` y `coordinated_program_name` ya implementados
- Agregar un componente visual destacado en la parte superior del dashboard
- Seguir el design system Aurora16 (Neo-Academia Institucional)

## Architecture

### Component Structure

```
Coordinator Dashboard View
├── Program Info Card (nuevo)
│   ├── Icono de programa académico
│   ├── Nombre del programa (si existe)
│   └── Placeholder (si no existe)
└── Existing Dashboard Content
    └── Placeholder cards (sin cambios)
```

### Data Flow

```
1. Usuario coordinador accede a /coordinator
2. BaseController valida rol de coordinador
3. DashboardController#index se ejecuta
4. Vista accede a current_user.coordinated_program
5. Vista renderiza:
   - Si coordinated_program existe → Muestra nombre
   - Si coordinated_program es nil → Muestra placeholder
```

## Components and Interfaces

### Controller Changes

**Coordinator::DashboardController**
- No requiere cambios en el controlador
- La vista accederá directamente a `current_user.coordinated_program`
- Aprovecha la eager loading si es necesario para optimización

### View Changes

**app/views/coordinator/dashboard/index.html.erb**
- Agregar un card destacado en la parte superior del dashboard
- Mostrar información del programa académico coordinado
- Implementar lógica condicional para manejar ausencia de programa

### Model Usage

**User Model** (sin cambios, ya implementado)
- `coordinated_program`: Asociación has_one con AcademicProgram
- `has_coordinated_program?`: Método helper para verificar presencia
- `coordinated_program_name`: Método helper para obtener nombre

**AcademicProgram Model** (sin cambios)
- Relación `belongs_to :coordinator` ya existente

## Data Models

No se requieren cambios en los modelos. La estructura actual ya soporta la funcionalidad:

```ruby
# User model (existente)
has_one :coordinated_program,
        class_name: "AcademicProgram",
        foreign_key: :coordinator_id,
        dependent: :nullify

# AcademicProgram model (existente)
belongs_to :coordinator,
           class_name: "User",
           optional: true
```

## Error Handling

### Null Safety
- Usar safe navigation operator (`&.`) al acceder a atributos del programa
- Verificar presencia con `has_coordinated_program?` antes de mostrar detalles
- Renderizar placeholder cuando `coordinated_program` es nil

### Edge Cases
- Coordinador sin programa asignado: Mostrar placeholder informativo
- Programa académico eliminado: La relación `dependent: :nullify` maneja esto automáticamente
- Múltiples coordinadores: Validación ya existe en AcademicProgram model

## Testing Strategy

### Manual Testing
- Verificar visualización con coordinador que tiene programa asignado
- Verificar placeholder con coordinador sin programa asignado
- Verificar que no hay errores en logs cuando no existe programa

### Request Specs (opcional)
- Test para coordinador con programa: verifica presencia del nombre
- Test para coordinador sin programa: verifica presencia del placeholder

## UI/UX Design

### Visual Design

**Card de Programa Académico:**
- Posición: Parte superior del dashboard, antes de las tarjetas existentes
- Estilo: Card destacado con borde y sombra suave (design system Aurora16)
- Color: Usar colores neutral para estado normal, info para placeholder
- Icono: Icono de programa académico (libro o diploma)

**Con Programa Asignado:**
```
┌─────────────────────────────────────────────┐
│ 📚 Programa Académico                       │
│                                             │
│ Desarrollo de Sistemas de Información      │
│ Código: DSI-2024                           │
└─────────────────────────────────────────────┘
```

**Sin Programa Asignado:**
```
┌─────────────────────────────────────────────┐
│ ℹ️  Programa Académico                      │
│                                             │
│ No tienes un programa académico asignado   │
└─────────────────────────────────────────────┘
```

### Responsive Behavior
- Desktop: Card de ancho completo con padding generoso
- Mobile: Card adaptado con padding reducido
- Texto: Responsive con truncamiento si es necesario

## Dependencies

### Existing Dependencies (no changes needed)
- Rails 8.1
- Tailwind CSS 4.3
- Design System Aurora16 helpers

### Design System Components
- `card_classes`: Para el contenedor del card
- `heading_classes`: Para títulos si es necesario
- Colores: `neutral-*`, `info-*` del design system

## Implementation Phases

### Phase 1: Vista Básica
1. Agregar card de programa académico en dashboard
2. Implementar lógica condicional (con/sin programa)
3. Aplicar estilos del design system

### Phase 2: Refinamiento (opcional)
1. Agregar información adicional del programa (código, organización)
2. Mejorar iconografía y visual design
3. Agregar animaciones sutiles

## Rationale for Key Decisions

### Decisión 1: No modificar controlador
**Razón:** La asociación `coordinated_program` ya está disponible a través de `current_user`, no se requiere lógica adicional en el controlador. Esto mantiene el controlador simple y delgado.

### Decisión 2: Usar métodos helper existentes
**Razón:** Los métodos `has_coordinated_program?` y `coordinated_program_name` ya están implementados en el modelo User, proporcionando una API limpia y segura para la vista.

### Decisión 3: Card destacado en la parte superior
**Razón:** El programa académico es el contexto principal del coordinador, debe ser visible inmediatamente al acceder al dashboard. Colocarlo en la parte superior asegura máxima visibilidad.

### Decisión 4: Placeholder informativo vs error
**Razón:** Un coordinador sin programa asignado es un estado válido del sistema (puede estar en proceso de asignación). Un placeholder informativo es más amigable que un mensaje de error.

### Decisión 5: Seguir design system Aurora16
**Razón:** Mantener consistencia visual con el resto de la aplicación. Usar los helpers y colores del design system asegura una experiencia coherente.

## Security Considerations

- La información del programa académico solo es visible para el coordinador autenticado
- El `BaseController` ya valida el rol de coordinador antes de acceder
- No se expone información sensible, solo nombre y código del programa
- La relación `coordinated_program` está protegida por la autenticación de Devise

## Performance Considerations

- La asociación `coordinated_program` es una relación 1:1, no genera N+1 queries
- Si se necesita optimización, se puede agregar eager loading en el controlador: `@coordinated_program = current_user.coordinated_program`
- El impacto en performance es mínimo (una query adicional solo si se accede al programa)
