---
inclusion: manual
---

# Commit Message Conventions

Cuando el usuario complete una tarea de un spec, SIEMPRE sugerir un nombre de commit siguiendo este formato:

```
{Descripción clara de la tarea} ({TASK-ID})
```

## Reglas

1. **Descripción clara**: Usar verbo en infinitivo (Agregar, Configurar, Implementar, Actualizar, etc.)
2. **Task ID**: Incluir el ID completo de la tarea (ej: INT-001-BOLT-001)
3. **Idioma**: Español
4. **Longitud**: Máximo 72 caracteres para la primera línea
5. **Solo sugerir**: NO ejecutar el commit, solo proporcionar el mensaje

## Ejemplos

```
Agregar RSpec y dependencias de testing (INT-001-BOLT-001)
Configurar generators de Rails para RSpec (INT-001-BOLT-002)
Crear estructura de directorios para specs (INT-001-BOLT-003)
Implementar factory para User (INT-002-BOLT-005)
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

**IMPORTANTE**: Solo proporcionar el mensaje, NO ejecutar `git commit`.
