---
inclusion: always
---

# Specs Conventions

Este documento establece las convenciones y estándares para la creación de specs en el proyecto Aurora16.

## Estructura de Directorios

Todos los specs se organizan en `.kiro/specs/` con la siguiente estructura:

```
.kiro/specs/
└── {spec-id}-{nombre-descriptivo}/
    ├── intent.md (documento inicial proporcionado por el usuario)
    ├── requirements.md
    ├── design.md
    ├── tasks.md
    └── adr-{numero}-{nombre-decision}.md (opcional, según necesidad)
```

## Documento de Intent

El usuario proporciona un documento de Intent al inicio del spec con el siguiente formato:

```markdown
**INTENT ID:** INT-XXX
**CATEGORÍA:** {Categoría del intent}
**NOMBRE DEL INTENT:** {Nombre descriptivo}

## NECESIDAD / PROBLEMA
[Descripción del problema o necesidad]

## OBJETIVO DEL INTENT
[Objetivo principal del intent]

## ALCANCE
- [Punto de alcance 1]
- [Punto de alcance 2]

## NO INCLUYE
- [Exclusión 1]
- [Exclusión 2]

## CRITERIOS DE ACEPTACIÓN
- [Criterio 1]
- [Criterio 2]

## EVIDENCIA ESPERADA
- [Evidencia 1]
- [Evidencia 2]
```

**Importante**: El agente debe extraer el Intent ID de este documento y usarlo como base para todos los IDs del spec.

## Sistema de Identificación

### Spec ID (Intent ID)

El Intent ID se extrae del documento de Intent proporcionado por el usuario y sigue el patrón:

```
INT-{NUMERO}-{nombre-kebab-case}
```

**Proceso**:
1. El usuario proporciona un documento de Intent con el campo `**INTENT ID:** INT-XXX`
2. El agente extrae el Intent ID (ej: `INT-001`)
3. El agente crea el directorio del spec usando el Intent ID más el nombre descriptivo en kebab-case
4. Todos los IDs de requirements, tasks, y ADRs se basan en este Intent ID

**Ejemplos**:
- Intent ID: `INT-001` → Directorio: `int-001-agregar-framework-para-testing`
- Intent ID: `INT-002` → Directorio: `int-002-generacion-automatica-silabos`
- Intent ID: `INT-003` → Directorio: `int-003-sistema-notificaciones`

### Requirements IDs

Los requirements dentro de `requirements.md` siguen el patrón:

```
{SPEC-ID}-{NUMERO}
```

**Ejemplo** (para spec `int-001-agregar-framework-para-testing`):
- `INT-001-1`: Requirement principal 1
- `INT-001-2`: Requirement principal 2
- `INT-001-3`: Requirement principal 3

**Acceptance Criteria**: Los Acceptance Criteria se numeran dentro de cada requirement (1., 2., 3., etc.) pero NO tienen IDs propios. Son parte del requirement padre.

**IMPORTANTE**: Al referenciar requirements en tasks, usar SOLO el ID del requirement principal (ej: `INT-001-1`, `INT-001-2`), NO usar sub-numeración como `INT-001-1.1` o `INT-001-1.2` porque los Acceptance Criteria no tienen IDs independientes.

### Task IDs (BOLT IDs)

Las tareas en `tasks.md` usan el patrón BOLT para trazabilidad en AI-DLC:

```
{SPEC-ID}-BOLT-{NUMERO}
```

**Reglas importantes**:
- Solo las tareas de **alto nivel** llevan código BOLT
- Las **sub-tareas** usan numeración simple (1.1, 1.2, etc.)
- Las tareas opcionales se marcan con asterisco: `[ ]*`

**Ejemplo** (para spec `int-001-agregar-framework-para-testing`):
```markdown
- [ ] INT-001-BOLT-001: Configurar RSpec y dependencias
  - Agregar gems al Gemfile
  - Ejecutar bundle install
  - _Requirements: INT-001-1_

- [ ] INT-001-BOLT-002: Configurar Rails generators
- [ ] 2.1 Modificar config/application.rb
  - Configurar RSpec como framework
  - _Requirements: INT-001-1_

- [ ]* INT-001-BOLT-003: Tarea opcional
  - Esta tarea es opcional (marcada con *)
  - _Requirements: INT-001-2_
```

**Nota sobre referencias**: Las tareas referencian el requirement completo (ej: `INT-001-1`), no los Acceptance Criteria individuales. Si una tarea cubre múltiples requirements, se listan separados por comas: `_Requirements: INT-001-1, INT-001-2_`

### ADR IDs

Los Architecture Decision Records siguen el patrón:

```
adr-{numero}-{nombre-decision-kebab-case}.md
```

**Numeración**:
- Secuencial dentro del spec (adr-001, adr-002, etc.)
- Independiente entre specs diferentes

**Ejemplo**:
- `adr-001-testing-framework-selection.md`
- `adr-002-database-choice.md`

## Formato de Requirements

Los requirements deben seguir:

1. **Formato EARS** (Easy Approach to Requirements Syntax)
2. **Reglas de calidad INCOSE**
3. **Estructura**:
   - Introduction
   - Glossary (definir todos los términos técnicos)
   - Requirements (con User Stories y Acceptance Criteria)

**Ejemplo de Requirement**:

```markdown
### Requirement INT-001-1

**User Story:** Como desarrollador, quiero tener un framework de testing instalado, para poder validar el comportamiento del código.

#### Acceptance Criteria

1. THE Aurora16 SHALL include a testing framework compatible with Rails 8.1
2. THE Aurora16 SHALL provide configuration files for the testing framework
3. WHEN a Developer executes the test command, THE Aurora16 SHALL run tests and display results
```

## Formato de Design

El documento de diseño debe incluir:

1. **Overview**: Resumen de la solución y decisiones clave
2. **Architecture**: Diagrama y descripción de la arquitectura
3. **Components and Interfaces**: Detalle de componentes principales
4. **Data Models**: Modelos de datos y estructuras
5. **Error Handling**: Estrategia de manejo de errores
6. **Testing Strategy**: Estrategia de testing (si aplica)
7. **Dependencies**: Gems, librerías, y dependencias externas
8. **Documentation Structure**: Estructura de documentación a crear
9. **Implementation Phases**: Fases de implementación
10. **Rationale for Key Decisions**: Justificación de decisiones importantes

## Formato de Tasks

Las tareas deben:

1. **Ser accionables**: Cada tarea debe poder ejecutarse por un coding agent
2. **Referenciar requirements**: Usar `_Requirements: INT-001-1.1, INT-001-1.2_`
3. **Ser incrementales**: Cada tarea construye sobre las anteriores
4. **Enfocarse en código**: Solo tareas de escritura, modificación, o testing de código
5. **Marcar opcionales**: Usar `[ ]*` para tareas opcionales (testing adicional, documentación extendida)

**Estructura**:
```markdown
- [ ] {SPEC-ID}-BOLT-{NUM}: Descripción de tarea principal
  - Detalle de implementación 1
  - Detalle de implementación 2
  - _Requirements: {REQ-ID-1}, {REQ-ID-2}_

- [ ] {NUM}.{SUBNUM} Sub-tarea (sin BOLT)
  - Detalle específico
  - _Requirements: {REQ-ID}_

- [ ]* {SPEC-ID}-BOLT-{NUM}: Tarea opcional
  - Esta tarea es opcional
  - _Requirements: {REQ-ID}_
```

## Formato de ADR

Los ADRs deben seguir la estructura:

```markdown
# ADR-{NUM}: {Título de la Decisión}

## Context

[Descripción del problema o situación que requiere una decisión]

## Decision

[La decisión tomada]

## Rationale

[Razones detalladas de por qué se tomó esta decisión]
[Ventajas y desventajas consideradas]

## Consequences

### Positivas
- [Consecuencia positiva 1]
- [Consecuencia positiva 2]

### Negativas
- [Consecuencia negativa 1]
- [Consecuencia negativa 2]

### Mitigaciones
- [Cómo mitigar las consecuencias negativas]

## Status

**{Aceptado|Rechazado|Superseded}** - {Fecha}

## Notes

[Notas adicionales, referencias, o consideraciones futuras]
```

## Workflow de Creación de Specs

1. **Intent**: Usuario proporciona documento de Intent con Intent ID
2. **Extracción de ID**: Agente extrae el Intent ID del documento (ej: INT-001)
3. **Requirements**: Crear requirements.md con IDs basados en Intent ID (INT-001-1, INT-001-2, etc.)
4. **ADRs** (si necesario): Documentar decisiones técnicas importantes
5. **Design**: Crear design.md referenciando ADRs si existen
6. **Tasks**: Crear tasks.md con BOLTs basados en Intent ID (INT-001-BOLT-001, etc.)
7. **Review**: Usuario revisa cada documento antes de pasar al siguiente
8. **Implementation**: Ejecutar tareas una por una

## Convenciones de Nomenclatura

- **Archivos**: kebab-case (ej: `testing-framework-selection.md`)
- **IDs**: UPPERCASE para tipo, números para secuencia (ej: `INT-001-BOLT-003`)
- **Directorios de specs**: kebab-case con ID (ej: `int-001-agregar-framework`)

## Referencias entre Documentos

- **En design.md**: Referenciar ADRs como `[ADR-001](./adr-001-nombre.md)`
- **En tasks.md**: Referenciar requirements usando SOLO el ID principal como `_Requirements: INT-001-1, INT-001-2_` (NO usar sub-numeración como INT-001-1.1)
- **En ADRs**: Referenciar otros ADRs si hay dependencias

**Regla crítica**: Los Acceptance Criteria NO tienen IDs propios. Solo los requirements principales tienen IDs. Al referenciar en tasks, usar el ID del requirement completo.

## Tareas Opcionales

Las tareas marcadas con `*` son opcionales y se usan para:
- Unit tests adicionales
- Documentación extendida
- Features no críticos para MVP
- Optimizaciones de rendimiento
- Cobertura de código adicional

**Importante**: El agente NO debe implementar tareas marcadas con `*` a menos que el usuario lo solicite explícitamente.

## Ejemplo Completo

Para un spec `int-005-sistema-notificaciones`:

**Estructura**:
```
.kiro/specs/int-005-sistema-notificaciones/
├── requirements.md
├── design.md
├── tasks.md
└── adr-001-push-notification-provider.md
```

**Requirements IDs**:
- INT-005-1, INT-005-2, INT-005-3 (solo requirements principales tienen IDs)
- Los Acceptance Criteria se numeran 1., 2., 3., etc. dentro de cada requirement pero NO tienen IDs propios

**Task IDs**:
- INT-005-BOLT-001, INT-005-BOLT-002, INT-005-BOLT-003
- Sub-tareas: 1.1, 1.2, 2.1, 2.2

**ADR**:
- adr-001-push-notification-provider.md

## Notas Importantes

1. **Consistencia**: Mantener el mismo formato en todos los specs
2. **Trazabilidad**: Siempre referenciar requirements en tasks
3. **Claridad**: IDs deben ser auto-explicativos
4. **Simplicidad**: No sobre-complicar la numeración
5. **AI-DLC**: Los BOLTs facilitan la integración con sistemas de gestión
