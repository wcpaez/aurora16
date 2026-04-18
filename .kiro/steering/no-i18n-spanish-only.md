---
inclusion: always
---

# Reglas de Desarrollo Aurora16

## 1. No usar i18n - Español directo en HTML

### Contexto

Aurora16 es una aplicación exclusivamente en español para el mercado peruano. No hay planes de internacionalización.

### Regla

**NUNCA usar i18n/traducciones en las vistas**. Escribir todo el texto directamente en español en los archivos HTML/ERB.

#### ❌ Incorrecto

```erb
<h1><%= t('app.syllabus.title') %></h1>
<label><%= t('app.learning_sessions.general_info.academic_program') %></label>
```

#### ✅ Correcto

```erb
<h1>Sílabo</h1>
<label>Programa de Estudios</label>
```

### Excepciones

- **Fechas**: Usar `I18n.l(date, format: :long)` para formatear fechas en español
- **Enums de ActiveRecord**: Usar `I18n.t("activerecord.attributes.model.enum.value")` solo cuando sea necesario traducir valores de base de datos

### Rationale

- Simplifica el código (no hay archivos de traducción que mantener)
- Más rápido de desarrollar (escribir directo en español)
- Más fácil de leer y mantener
- No hay overhead de i18n en runtime
- La aplicación es y será solo en español

### Aplicación

Esta regla aplica a:
- Títulos y encabezados
- Labels de formularios
- Textos de botones
- Mensajes de error y éxito
- Contenido estático
- Tooltips y ayudas

Esta regla NO aplica a:
- Formateo de fechas (usar I18n.l)
- Traducción de enums de ActiveRecord (cuando sea necesario)

## 2. No incluir tareas de verificación manual en specs

### Contexto

Los specs deben contener solo tareas de código que un agente puede ejecutar automáticamente.

### Regla

**NUNCA incluir tareas de verificación manual** en los archivos `tasks.md` de los specs. Las tareas deben ser accionables por un coding agent.

#### ❌ Incorrecto (tareas de verificación manual)

```markdown
- [ ] BOLT-007: Verificar responsive design
  - Probar en mobile, tablet y desktop
  - Verificar scroll horizontal
  - Verificar contraste de colores

- [ ] BOLT-008: Probar con diferentes escenarios
  - Probar con datos completos
  - Probar con datos mínimos
  - Verificar manejo de errores
```

#### ✅ Correcto (tareas de código)

```markdown
- [ ] BOLT-007: Implementar responsive design
  - Agregar clases responsive de Tailwind (sm:, md:, lg:)
  - Agregar overflow-x-auto para scroll horizontal
  - Aplicar text-xs en mobile y text-sm en desktop

- [ ] BOLT-008: Implementar manejo de errores
  - Agregar safe navigation operator (&.) para valores nulos
  - Implementar fallback a "-" para campos opcionales
  - Agregar validación de datos antes de renderizar
```

### Rationale

- Las tareas de verificación manual no son ejecutables por un coding agent
- La verificación debe hacerse después de la implementación, no como parte del spec
- Los specs deben enfocarse en "qué código escribir", no en "cómo probarlo manualmente"
- Las pruebas automatizadas (tests) son preferibles a verificaciones manuales

### Aplicación

Evitar tareas que incluyan:
- "Verificar que..."
- "Probar en diferentes..."
- "Comparar visualmente..."
- "Revisar que..."
- "Validar manualmente..."

Preferir tareas que incluyan:
- "Implementar..."
- "Crear..."
- "Modificar..."
- "Agregar..."
- "Escribir..."
