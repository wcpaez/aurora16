---
inclusion: manual
---

# Commit Message Conventions

Cuando el usuario complete una tarea de un spec, SIEMPRE sugerir un nombre de commit siguiendo este formato:

```
{Descripción clara de la tarea} ({TASK-ID})
```

## Reglas CRÍTICAS

1. **NUNCA usar prefijos tipo Conventional Commits**: NO usar `feat:`, `fix:`, `chore:`, `test:`, etc.
2. **Descripción clara**: Usar verbo en infinitivo (Agregar, Configurar, Implementar, Actualizar, Crear, etc.)
3. **Task ID**: Incluir el ID completo de la tarea entre paréntesis (ej: INT-001-BOLT-001)
4. **Idioma**: Español
5. **Longitud**: Máximo 72 caracteres para la primera línea
6. **Solo sugerir**: NO ejecutar el commit, solo proporcionar el mensaje

## Ejemplos CORRECTOS

```
Agregar RSpec y dependencias de testing (INT-001-BOLT-001)
Configurar generators de Rails para RSpec (INT-001-BOLT-002)
Crear archivos de soporte para RSpec (INT-001-BOLT-003)
Crear factories para User y Organization (INT-001-BOLT-004)
Crear request specs para App::Courses (INT-001-BOLT-006)
```

## Ejemplos INCORRECTOS (NO USAR)

```
feat: Agregar RSpec (INT-001-BOLT-001)  ❌ NO usar feat:
test(rspec): Configurar RSpec (INT-001-BOLT-002)  ❌ NO usar test:
chore: Crear factories (INT-001-BOLT-004)  ❌ NO usar chore:
```

## Cuándo sugerir

- Después de completar una tarea BOLT
- Cuando el usuario pregunte explícitamente por un nombre de commit
- Al finalizar cambios significativos en el código

## Formato de respuesta

Proporcionar el mensaje de commit en un bloque de código markdown:

```
{Mensaje de commit aquí}
```

**IMPORTANTE**:
- Solo proporcionar el mensaje, NO ejecutar `git commit`
- NUNCA usar prefijos de Conventional Commits (feat:, fix:, etc.)
- Siempre empezar con verbo en infinitivo directamente
