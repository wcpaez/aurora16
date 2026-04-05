# Guía de Creación de Templates de Sílabo

Esta guía te ayudará a crear templates Word personalizados para la generación automática de sílabos en Aurora16.

## Tabla de Contenidos

1. [Introducción](#introducción)
2. [Requisitos Previos](#requisitos-previos)
3. [Crear un Template desde Cero](#crear-un-template-desde-cero)
4. [Sintaxis Jinja2](#sintaxis-jinja2)
5. [Ejemplos de Secciones Comunes](#ejemplos-de-secciones-comunes)
6. [Manejo de Valores Opcionales](#manejo-de-valores-opcionales)
7. [Tips de Formato y Estilos](#tips-de-formato-y-estilos)
8. [Troubleshooting](#troubleshooting)

---

## Introducción

Aurora16 utiliza la librería **docxtpl** para generar documentos Word desde templates. Esta librería usa la sintaxis **Jinja2** para insertar variables dinámicas y crear estructuras repetitivas (loops) en el documento.

**¿Qué puedes hacer con un template?**
- Insertar datos dinámicos del sílabo (nombres, fechas, códigos, etc.)
- Crear tablas con contenido repetitivo (cronograma semanal)
- Mostrar u ocultar secciones según disponibilidad de datos
- Mantener formato profesional y consistente

**Archivo de referencia**: Consulta `docs/SYLLABUS_TEMPLATE_VARIABLES.md` para ver todas las variables disponibles.

---

## Requisitos Previos

### Software Necesario
- **Microsoft Word** (2016 o superior) o **LibreOffice Writer** (6.0 o superior)
- Conocimientos básicos de edición de documentos Word
- Familiaridad con conceptos de variables y loops (no es necesario ser programador)

### Antes de Empezar
1. Lee el documento `SYLLABUS_TEMPLATE_VARIABLES.md` para conocer todas las variables disponibles
2. Revisa el template de ejemplo en `docs/templates/syllabus_template_sample.docx`
3. Ten a mano la estructura que deseas para tu sílabo

---

## Crear un Template desde Cero

### Paso 1: Crear el Documento Base

1. Abre Microsoft Word o LibreOffice Writer
2. Crea un nuevo documento en blanco
3. Configura el tamaño de página (generalmente A4)
4. Configura los márgenes (recomendado: 2.5 cm en todos los lados)

### Paso 2: Diseñar la Estructura

Diseña la estructura visual de tu sílabo. Ejemplo de estructura típica:

```
┌─────────────────────────────────────────┐
│  ENCABEZADO INSTITUCIONAL               │
│  - Logo (opcional)                      │
│  - Nombre de la institución             │
│  - Título: "SÍLABO"                     │
├─────────────────────────────────────────┤
│  I. INFORMACIÓN GENERAL                 │
│  - Datos del programa                   │
│  - Datos de la unidad didáctica         │
│  - Datos del instructor                 │
├─────────────────────────────────────────┤
│  II. SUMILLA                            │
│  - Descripción del curso                │
├─────────────────────────────────────────┤
│  III. COMPETENCIAS                      │
│  - Competencia de la unidad             │
├─────────────────────────────────────────┤
│  IV. CAPACIDADES                        │
│  - Tabla de capacidades                 │
├─────────────────────────────────────────┤
│  V. CRONOGRAMA SEMANAL                  │
│  - Tabla con semanas                    │
├─────────────────────────────────────────┤
│  VI. METODOLOGÍA                        │
│  VII. RECURSOS DIDÁCTICOS               │
│  VIII. EVALUACIÓN                       │
│  IX. INSTRUMENTOS DE EVALUACIÓN         │
│  X. BIBLIOGRAFÍA                        │
└─────────────────────────────────────────┘
```

### Paso 3: Aplicar Estilos

1. Define estilos para títulos (Título 1, Título 2, Título 3)
2. Define estilo para párrafos normales
3. Define estilos para tablas
4. Aplica fuentes institucionales (si las tienes)

### Paso 4: Insertar Variables

Ahora reemplaza el contenido estático con variables Jinja2. Por ejemplo:

**Antes:**
```
Institución: Instituto Tecnológico XYZ
```

**Después:**
```
Institución: {{organization_name}}
```

---

## Sintaxis Jinja2

### Variables Simples

Para insertar una variable, usa dobles llaves `{{ }}`:

```jinja2
{{variable_name}}
```

**Ejemplos:**
```jinja2
Institución: {{organization_name}}
Programa: {{academic_program_name}}
Código: {{didactic_unit_code}}
Instructor: {{instructor_name}}
Email: {{instructor_email}}
```

**Importante**: No agregues espacios extra dentro de las llaves:
- ✅ Correcto: `{{variable}}`
- ❌ Incorrecto: `{{ variable }}`

### Loops (Bucles)

Para repetir contenido, usa la estructura `{% for %}...{% endfor %}`:

```jinja2
{% for item in array %}
  Contenido que se repite para cada elemento
  {{item.campo}}
{% endfor %}
```

**Ejemplo con secciones:**
```jinja2
{% for section in sections %}
{{section.type_label}}

{{section.content}}

{% endfor %}
```

**Ejemplo con semanas (tabla):**
```jinja2
{% for week in weeks %}
| {{week.week_number}} | {{week.start_date}} | {{week.learning_session}} |
{% endfor %}
```

### Condicionales

Para mostrar contenido solo si una variable existe, usa `{% if %}...{% endif %}`:

```jinja2
{% if variable %}
  Contenido que se muestra solo si la variable existe
{% endif %}
```

**Ejemplo:**
```jinja2
{% if modular_certification_name %}
Módulo: {{modular_certification_name}}
{% endif %}

{% if capacity %}
Capacidad: {{capacity}} estudiantes
{% endif %}
```

**Con else:**
```jinja2
{% if section.content %}
{{section.content}}
{% else %}
[Contenido no disponible]
{% endif %}
```

### Combinando Loops y Condicionales

Puedes combinar loops con condicionales:

```jinja2
{% for week in weeks %}
Semana {{week.week_number}}: {{week.start_date}} - {{week.end_date}}

{% if week.learning_session %}
Sesión: {{week.learning_session}}
{% endif %}

{% if week.content_description %}
Contenido: {{week.content_description}}
{% endif %}

{% if week.evaluation_instrument %}
Evaluación: {{week.evaluation_instrument}}
{% endif %}

{% endfor %}
```

---

## Ejemplos de Secciones Comunes

### Encabezado Institucional

```jinja2
SÍLABO

Institución: {{organization_name}}
Programa Académico: {{academic_program_name}}
Plan Curricular: {{curriculum_plan_name}}
{% if modular_certification_name %}
Módulo: {{modular_certification_name}}
{% endif %}
Período Académico: {{academic_period_name}}
```

### Información General (Tabla)

```jinja2
┌─────────────────────────────────────────────────────────┐
│ I. INFORMACIÓN GENERAL                                  │
├─────────────────────────────────────────────────────────┤
│ Unidad Didáctica:    {{didactic_unit_name}}            │
│ Código:              {{full_code}}                      │
│ Créditos:            {{total_credits}}                  │
│   - Teóricos:        {{theoretical_credits}}            │
│   - Prácticos:       {{practical_credits}}              │
│ Horas Semanales:     {{total_hours}}                    │
│   - Teóricas:        {{theoretical_hours}}              │
│   - Prácticas:       {{practical_hours}}                │
│ Modalidad:           {{modality}}                       │
│ Turno:               {{shift}}                          │
│ Fecha de Inicio:     {{start_date}}                     │
│ Docente:             {{instructor_name}}                │
│ Email:               {{instructor_email}}               │
└─────────────────────────────────────────────────────────┘
```

### Secciones Generadas por IA

```jinja2
{% for section in sections %}
{% if section.type != 'general_info' and section.type != 'capabilities' and section.type != 'weekly_schedule' %}

{{section.type_label}}

{% if section.content %}
{{section.content}}
{% else %}
[Esta sección está pendiente de generación]
{% endif %}

{% endif %}
{% endfor %}
```

**Nota**: Este ejemplo excluye las secciones que tienen formato especial (información general, capacidades, cronograma).

### Tabla de Capacidades

```jinja2
IV. CAPACIDADES

{% for section in sections %}
{% if section.type == 'capabilities' %}
{% if section.content %}
{{section.content}}
{% else %}
[Tabla de capacidades pendiente de generación]
{% endif %}
{% endif %}
{% endfor %}
```

### Cronograma Semanal (Tabla Completa)

```jinja2
V. CRONOGRAMA SEMANAL

┌────┬──────────┬─────────────────────┬──────────────────┬─────────────────┬──────────────────┬─────────────────┬────────────────┐
│ N° │   Tipo   │       Fechas        │ Indicador de     │ Sesión de       │ Descripción de   │ Indicadores de  │ Instrumento de │
│    │          │                     │ Capacidad        │ Aprendizaje     │ Contenido        │ Sesión          │ Evaluación     │
├────┼──────────┼─────────────────────┼──────────────────┼─────────────────┼──────────────────┼─────────────────┼────────────────┤
{% for week in weeks %}
│ {{week.week_number}} │ {{week.week_type_label}} │ {{week.start_date}} - {{week.end_date}} │ {{week.capacity_indicator}} │ {{week.learning_session}} │ {{week.content_description}} │ {{week.session_indicators}} │ {{week.evaluation_instrument}} │
{% endfor %}
└────┴──────────┴─────────────────────┴──────────────────┴─────────────────┴──────────────────┴─────────────────┴────────────────┘
```

**Nota**: En Word, crea la tabla con el formato deseado y coloca las variables en las celdas correspondientes.

### Cronograma Semanal (Versión Simplificada)

```jinja2
V. CRONOGRAMA SEMANAL

{% for week in weeks %}
Semana {{week.week_number}} ({{week.week_type_label}})
Fechas: {{week.start_date}} - {{week.end_date}}

{% if week.capacity_indicator %}
Indicador de Capacidad:
{{week.capacity_indicator}}
{% endif %}

{% if week.learning_session %}
Sesión de Aprendizaje: {{week.learning_session}}
{% endif %}

{% if week.content_description %}
Contenido:
{{week.content_description}}
{% endif %}

{% if week.session_indicators %}
Indicadores de Logro:
{{week.session_indicators}}
{% endif %}

{% if week.evaluation_instrument %}
Instrumento de Evaluación: {{week.evaluation_instrument}}
{% endif %}

────────────────────────────────────────────────────────

{% endfor %}
```

---

## Manejo de Valores Opcionales

Algunas variables pueden no tener valor (ser `null` o estar vacías). Es crucial manejarlas correctamente para evitar que el documento se vea mal o falle la generación.

### Variables Opcionales Comunes

- `modular_certification_name` - No todas las unidades pertenecen a un módulo
- `capacity` - No todas las secciones tienen capacidad definida
- `academic_approach` - Es opcional al crear el sílabo
- `section.content` - Puede estar vacío si la sección no se generó
- Campos de `week` - Muchos campos del cronograma pueden estar vacíos

### Estrategia 1: Ocultar la Línea Completa

```jinja2
{% if modular_certification_name %}
Módulo: {{modular_certification_name}}
{% endif %}
```

Si `modular_certification_name` es `null`, toda la línea desaparece.

### Estrategia 2: Mostrar Valor por Defecto

```jinja2
{% if section.content %}
{{section.content}}
{% else %}
[Contenido pendiente de generación]
{% endif %}
```

### Estrategia 3: Mostrar Solo si Existe (en Tablas)

```jinja2
{% for week in weeks %}
Semana {{week.week_number}}

{% if week.learning_session %}
Sesión: {{week.learning_session}}
{% endif %}

{% if week.evaluation_instrument %}
Evaluación: {{week.evaluation_instrument}}
{% endif %}
{% endfor %}
```

### Estrategia 4: Valor por Defecto Inline

```jinja2
Capacidad: {% if capacity %}{{capacity}} estudiantes{% else %}No especificada{% endif %}
```

### Ejemplo Completo con Manejo de Opcionales

```jinja2
INFORMACIÓN DEL CURSO

Unidad Didáctica: {{didactic_unit_name}}
Código: {{full_code}}
{% if modular_certification_name %}
Módulo: {{modular_certification_name}}
{% endif %}
Modalidad: {{modality}}
{% if capacity %}
Capacidad: {{capacity}} estudiantes
{% endif %}
Turno: {{shift}}

INSTRUCTOR
Nombre: {{instructor_name}}
Email: {{instructor_email}}

{% if academic_approach %}
ENFOQUE ACADÉMICO
{{academic_approach}}
{% endif %}
```

---

## Tips de Formato y Estilos

### 1. Usa Estilos de Word

No apliques formato directo (negrita, tamaño de fuente, etc.) a las variables. En su lugar:

1. Crea estilos personalizados en Word (Título 1, Título 2, Párrafo Normal, etc.)
2. Aplica los estilos a los párrafos que contienen variables
3. Las variables heredarán el formato del estilo

**Ejemplo:**
```
Título 1: "I. INFORMACIÓN GENERAL"
Párrafo Normal: "Unidad Didáctica: {{didactic_unit_name}}"
```

### 2. Tablas Profesionales

Para crear tablas con buen aspecto:

1. Crea la tabla en Word con el diseño deseado
2. Aplica un estilo de tabla (Diseño de Tabla > Estilos de Tabla)
3. Coloca las variables en las celdas
4. Para loops en tablas, coloca el `{% for %}` en la primera celda de la fila a repetir

**Ejemplo de tabla con loop:**

| Semana | Fechas | Sesión |
|--------|--------|--------|
| `{% for week in weeks %}` | | |
| `{{week.week_number}}` | `{{week.start_date}} - {{week.end_date}}` | `{{week.learning_session}}` |
| `{% endfor %}` | | |

### 3. Espaciado y Márgenes

- Usa espaciado entre párrafos (6-12 pt) en lugar de líneas en blanco
- Configura márgenes consistentes (2.5 cm recomendado)
- Usa sangría para listas y sub-secciones

### 4. Fuentes Recomendadas

**Para documentos académicos:**
- Títulos: Arial, Calibri, o Helvetica (11-14 pt, negrita)
- Cuerpo: Arial, Calibri, Times New Roman (10-11 pt)
- Tablas: Misma fuente que el cuerpo (9-10 pt)

**Para documentos institucionales:**
- Usa las fuentes oficiales de tu institución
- Mantén consistencia en todo el documento

### 5. Colores y Bordes

- Usa colores institucionales para encabezados
- Aplica bordes sutiles a tablas (1 pt, color gris)
- Evita colores muy brillantes o difíciles de leer

### 6. Saltos de Página

Inserta saltos de página donde sea necesario:
- Después del encabezado institucional
- Entre secciones principales
- Antes del cronograma semanal (si es muy largo)

### 7. Encabezados y Pies de Página

Puedes usar variables en encabezados y pies de página:

**Encabezado:**
```jinja2
{{organization_name}} | {{academic_program_name}}
```

**Pie de página:**
```jinja2
{{didactic_unit_name}} - {{full_code}} | Página [número de página]
```

### 8. Listas y Viñetas

Para contenido generado por IA que puede incluir listas:

```jinja2
{% if section.content %}
{{section.content}}
{% endif %}
```

El contenido puede incluir saltos de línea y formato básico que se respetará.

### 9. Alineación

- Títulos: Centrados o alineados a la izquierda
- Cuerpo: Justificado o alineado a la izquierda
- Tablas: Contenido centrado o alineado a la izquierda según el tipo de dato

### 10. Imágenes y Logos

Si quieres incluir el logo de la institución:

1. Inserta la imagen en el template
2. Ajusta el tamaño y posición
3. La imagen se mantendrá en todos los documentos generados

**Nota**: Actualmente no hay variables para imágenes dinámicas, pero puedes incluir imágenes estáticas en el template.

---

## Troubleshooting

### Problema 1: El documento no se genera

**Síntomas:**
- Error al aprobar el sílabo
- Mensaje: "Error al generar el documento"

**Posibles causas y soluciones:**

1. **Sintaxis Jinja2 incorrecta**
   - Verifica que todas las llaves estén balanceadas: `{{variable}}`, `{% if %}...{% endif %}`
   - Verifica que los nombres de variables sean correctos (consulta `SYLLABUS_TEMPLATE_VARIABLES.md`)
   - No uses espacios extra: `{{variable}}` no `{{ variable }}`

2. **Template corrupto**
   - Abre el template en Word y guárdalo nuevamente
   - Verifica que el archivo sea .docx (no .doc)
   - Intenta crear un template nuevo desde cero

3. **Archivo muy grande**
   - El límite es 10 MB
   - Reduce el tamaño de imágenes
   - Elimina contenido innecesario

### Problema 2: Variables no se reemplazan

**Síntomas:**
- El documento se genera pero muestra `{{variable}}` en lugar del valor

**Posibles causas y soluciones:**

1. **Nombre de variable incorrecto**
   - Verifica el nombre exacto en `SYLLABUS_TEMPLATE_VARIABLES.md`
   - Los nombres son case-sensitive: `organization_name` no `Organization_Name`

2. **Variable dentro de un campo de Word**
   - No uses campos de Word (Insert > Field)
   - Escribe las variables como texto normal

3. **Formato de texto especial**
   - Evita aplicar formato a partes de la variable
   - Ejemplo incorrecto: `{{organization` en negrita y `_name}}` en normal
   - Ejemplo correcto: `{{organization_name}}` todo con el mismo formato

### Problema 3: Formato se pierde o se ve mal

**Síntomas:**
- El documento se genera pero el formato no es el esperado
- Tablas desalineadas
- Espaciado inconsistente

**Posibles causas y soluciones:**

1. **Loops en tablas mal colocados**
   - El `{% for %}` debe estar en una celda completa
   - El `{% endfor %}` debe estar en una celda completa
   - Ejemplo correcto:
     ```
     | {% for week in weeks %} |  |  |
     | {{week.week_number}} | {{week.start_date}} | {{week.learning_session}} |
     | {% endfor %} |  |  |
     ```

2. **Estilos no aplicados correctamente**
   - Aplica estilos a párrafos completos, no a partes del texto
   - Usa estilos de Word en lugar de formato directo

3. **Saltos de línea extra**
   - Jinja2 puede generar saltos de línea extra
   - Usa `{%-` y `-%}` para controlar espacios:
     ```jinja2
     {%- for week in weeks -%}
     {{week.week_number}}
     {%- endfor -%}
     ```

### Problema 4: Contenido faltante o vacío

**Síntomas:**
- Secciones aparecen vacías
- Campos de tabla vacíos

**Posibles causas y soluciones:**

1. **Variable opcional sin manejo**
   - Usa condicionales para variables opcionales:
     ```jinja2
     {% if modular_certification_name %}
     Módulo: {{modular_certification_name}}
     {% endif %}
     ```

2. **Sección no generada**
   - Algunas secciones pueden no tener contenido si la generación falló
   - Usa un valor por defecto:
     ```jinja2
     {% if section.content %}
     {{section.content}}
     {% else %}
     [Contenido no disponible]
     {% endif %}
     ```

3. **Datos no disponibles en el sílabo**
   - Verifica que el sílabo tenga todos los datos necesarios
   - Regenera el sílabo si es necesario

### Problema 5: Errores de encoding o caracteres extraños

**Síntomas:**
- Caracteres como á, é, í, ó, ú, ñ se ven mal
- Símbolos extraños en el documento

**Posibles causas y soluciones:**

1. **Encoding del template**
   - Guarda el template en Word (no uses editores de texto)
   - Word maneja el encoding automáticamente

2. **Fuentes no disponibles**
   - Usa fuentes estándar (Arial, Calibri, Times New Roman)
   - Evita fuentes personalizadas que pueden no estar instaladas

### Problema 6: Template no se puede subir

**Síntomas:**
- Error al subir el template a la organización
- Mensaje: "Archivo no válido"

**Posibles causas y soluciones:**

1. **Formato de archivo incorrecto**
   - Debe ser .docx (no .doc, .docm, .dotx)
   - Guarda como "Documento de Word (.docx)"

2. **Archivo muy grande**
   - Límite: 10 MB
   - Comprime imágenes en Word (Archivo > Comprimir imágenes)

3. **Archivo corrupto**
   - Abre y guarda el archivo nuevamente
   - Intenta crear un nuevo template

### Problema 7: Loops no funcionan correctamente

**Síntomas:**
- Solo se muestra un elemento del array
- Se repite el mismo elemento varias veces
- Error en la generación

**Posibles causas y soluciones:**

1. **Sintaxis incorrecta**
   - Verifica que el loop esté completo:
     ```jinja2
     {% for item in array %}
     {{item.campo}}
     {% endfor %}
     ```
   - No olvides el `{% endfor %}`

2. **Nombre de array incorrecto**
   - Usa `sections` para secciones
   - Usa `weeks` para semanas
   - Verifica en `SYLLABUS_TEMPLATE_VARIABLES.md`

3. **Loop dentro de otro loop**
   - Puedes anidar loops, pero usa nombres diferentes:
     ```jinja2
     {% for section in sections %}
       {% for week in weeks %}
       ...
       {% endfor %}
     {% endfor %}
     ```

### Problema 8: Tablas se rompen o desbordan

**Síntomas:**
- Tablas salen de la página
- Celdas muy anchas o muy estrechas
- Contenido cortado

**Posibles causas y soluciones:**

1. **Ancho de columnas fijo**
   - Usa ancho automático o porcentajes
   - Permite que las celdas se ajusten al contenido

2. **Contenido muy largo**
   - Permite que las celdas se expandan verticalmente
   - Usa "Ajustar texto" en las propiedades de la celda

3. **Tabla muy ancha**
   - Reduce el número de columnas
   - Usa orientación horizontal (landscape) si es necesario
   - Reduce el tamaño de fuente en la tabla

### Recursos Adicionales

- **Documentación de variables**: `docs/SYLLABUS_TEMPLATE_VARIABLES.md`
- **Template de ejemplo**: `docs/templates/syllabus_template_sample.docx`
- **Documentación de Jinja2**: https://jinja.palletsprojects.com/
- **Documentación de docxtpl**: https://docxtpl.readthedocs.io/

### Contacto y Soporte

Si encuentras problemas no cubiertos en esta guía:

1. Verifica que estés usando la última versión del template
2. Revisa los logs del sistema para mensajes de error detallados
3. Contacta al administrador del sistema con:
   - Descripción del problema
   - Pasos para reproducirlo
   - Captura de pantalla del error (si aplica)
   - Copia del template (si es posible)

---

## Checklist de Validación

Antes de subir tu template, verifica:

- [ ] El archivo es .docx (no .doc)
- [ ] El tamaño es menor a 10 MB
- [ ] Todas las variables usan la sintaxis correcta: `{{variable}}`
- [ ] Todos los loops tienen `{% for %}` y `{% endfor %}`
- [ ] Todos los condicionales tienen `{% if %}` y `{% endif %}`
- [ ] Las variables opcionales tienen manejo con `{% if %}`
- [ ] Los nombres de variables coinciden con `SYLLABUS_TEMPLATE_VARIABLES.md`
- [ ] Las tablas tienen el formato correcto
- [ ] Los estilos están aplicados correctamente
- [ ] El documento se ve bien en Word
- [ ] Has probado el template generando un sílabo de prueba

---

## Conclusión

Crear templates de sílabo es un proceso iterativo. Empieza con un template simple y ve agregando complejidad gradualmente. Prueba cada cambio generando un sílabo de prueba antes de implementarlo en producción.

Recuerda:
- La sintaxis Jinja2 es poderosa pero simple
- Maneja siempre los valores opcionales
- Usa estilos de Word para mantener consistencia
- Prueba, prueba, prueba

¡Buena suerte creando tu template personalizado!
