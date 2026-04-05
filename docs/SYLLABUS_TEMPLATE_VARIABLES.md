# Variables del Template de Sílabo

Este documento describe todas las variables disponibles para usar en templates Word de sílabos usando la sintaxis Jinja2.

## Información General

El sistema genera un objeto JSON con todos los datos del sílabo que se pasa al template Word. Las variables se insertan usando la sintaxis `{{variable_name}}` y los loops usando `{% for item in array %}...{% endfor %}`.

## Variables Simples

### Información de la Organización y Programa

#### `organization_name`
- **Tipo**: String
- **Descripción**: Nombre de la institución educativa
- **Opcional**: No
- **Ejemplo**: `"Instituto de Educación Superior Tecnológico Público San Francisco"`

#### `academic_program_name`
- **Tipo**: String
- **Descripción**: Nombre del programa académico (carrera)
- **Opcional**: No
- **Ejemplo**: `"Desarrollo de Sistemas de Información"`

#### `curriculum_plan_name`
- **Tipo**: String
- **Descripción**: Nombre del plan curricular
- **Opcional**: No
- **Ejemplo**: `"Plan Curricular 2024-2028"`

#### `modular_certification_name`
- **Tipo**: String | null
- **Descripción**: Nombre de la certificación modular (si la unidad didáctica pertenece a un módulo)
- **Opcional**: Sí (puede ser null)
- **Ejemplo**: `"Módulo I: Desarrollo de Software"` o `null`
- **Uso en template**:
  ```jinja2
  {% if modular_certification_name %}
  Módulo: {{modular_certification_name}}
  {% endif %}
  ```

### Información de la Unidad Didáctica

#### `didactic_unit_name`
- **Tipo**: String
- **Descripción**: Nombre de la unidad didáctica (curso)
- **Opcional**: No
- **Ejemplo**: `"Programación Orientada a Objetos"`

#### `didactic_unit_code`
- **Tipo**: String
- **Descripción**: Código de la unidad didáctica
- **Opcional**: No
- **Ejemplo**: `"POO-101"`

#### `theoretical_credits`
- **Tipo**: Integer
- **Descripción**: Número de créditos teóricos
- **Opcional**: No
- **Ejemplo**: `2`

#### `practical_credits`
- **Tipo**: Integer
- **Descripción**: Número de créditos prácticos
- **Opcional**: No
- **Ejemplo**: `3`

#### `total_credits`
- **Tipo**: Integer
- **Descripción**: Total de créditos (suma de teóricos y prácticos)
- **Opcional**: No
- **Ejemplo**: `5`

#### `theoretical_hours`
- **Tipo**: Integer
- **Descripción**: Número de horas teóricas por semana
- **Opcional**: No
- **Ejemplo**: `2`

#### `practical_hours`
- **Tipo**: Integer
- **Descripción**: Número de horas prácticas por semana
- **Opcional**: No
- **Ejemplo**: `4`

#### `total_hours`
- **Tipo**: Integer
- **Descripción**: Total de horas por semana (suma de teóricas y prácticas)
- **Opcional**: No
- **Ejemplo**: `6`

### Información de la Oferta de Curso

#### `section_code`
- **Tipo**: String
- **Descripción**: Código de la sección del curso
- **Opcional**: No
- **Ejemplo**: `"A"`

#### `full_code`
- **Tipo**: String
- **Descripción**: Código completo del curso (código de unidad + código de sección)
- **Opcional**: No
- **Ejemplo**: `"POO-101-A"`

#### `modality`
- **Tipo**: String
- **Descripción**: Modalidad del curso (traducida al español)
- **Opcional**: No
- **Valores posibles**: `"Presencial"`, `"Virtual"`, `"Híbrida"`
- **Ejemplo**: `"Presencial"`

#### `capacity`
- **Tipo**: Integer | null
- **Descripción**: Capacidad máxima de estudiantes en la sección
- **Opcional**: Sí (puede ser null)
- **Ejemplo**: `30` o `null`
- **Uso en template**:
  ```jinja2
  {% if capacity %}
  Capacidad: {{capacity}} estudiantes
  {% endif %}
  ```

### Información del Instructor

#### `instructor_name`
- **Tipo**: String
- **Descripción**: Nombre formal del instructor (o nombre completo del usuario si no se especificó)
- **Opcional**: No
- **Ejemplo**: `"Dr. Juan Carlos Pérez Rodríguez"`

#### `instructor_email`
- **Tipo**: String
- **Descripción**: Email laboral del instructor (o email del usuario si no se especificó)
- **Opcional**: No
- **Ejemplo**: `"jperez@institucion.edu.pe"`

#### `shift`
- **Tipo**: String
- **Descripción**: Turno del curso
- **Opcional**: No
- **Ejemplo**: `"Mañana"`, `"Tarde"`, `"Noche"`

### Metadata del Sílabo

#### `start_date`
- **Tipo**: String
- **Descripción**: Fecha de inicio del curso en formato largo (español)
- **Opcional**: No
- **Ejemplo**: `"15 de marzo de 2024"`

#### `academic_period_name`
- **Tipo**: String
- **Descripción**: Nombre del período académico
- **Opcional**: No
- **Ejemplo**: `"Semestre 2024-I"`

#### `academic_approach`
- **Tipo**: String | null
- **Descripción**: Enfoque académico o metodología del curso
- **Opcional**: Sí (puede ser null)
- **Ejemplo**: `"Enfoque basado en proyectos con metodología ágil"` o `null`
- **Uso en template**:
  ```jinja2
  {% if academic_approach %}
  Enfoque Académico: {{academic_approach}}
  {% endif %}
  ```

## Arrays (Estructuras de Datos)

### `sections` (Array de Secciones del Sílabo)

Array que contiene las 10 secciones del sílabo. Cada elemento tiene la siguiente estructura:

#### Estructura de cada elemento:

```json
{
  "type": "general_info",
  "type_label": "Información General",
  "content": "Contenido de la sección...",
  "position": 1
}
```

#### Campos:

##### `section.type`
- **Tipo**: String
- **Descripción**: Tipo de sección (identificador interno)
- **Opcional**: No
- **Valores posibles**:
  - `"general_info"`
  - `"summary"`
  - `"competency_unit"`
  - `"capabilities"`
  - `"weekly_schedule"`
  - `"methodology"`
  - `"resources"`
  - `"evaluation"`
  - `"evaluation_instruments"`
  - `"bibliography"`

##### `section.type_label`
- **Tipo**: String
- **Descripción**: Etiqueta de la sección en español (para mostrar al usuario)
- **Opcional**: No
- **Valores posibles**:
  - `"Información General"`
  - `"Sumilla"`
  - `"Competencia de la Unidad Didáctica"`
  - `"Capacidades"`
  - `"Cronograma Semanal"`
  - `"Metodología"`
  - `"Recursos Didácticos"`
  - `"Evaluación"`
  - `"Instrumentos de Evaluación"`
  - `"Bibliografía"`

##### `section.content`
- **Tipo**: String | null
- **Descripción**: Contenido de la sección (puede ser texto largo con formato)
- **Opcional**: Sí (puede ser null si la sección no ha sido generada)
- **Ejemplo**: `"Esta unidad didáctica tiene como objetivo desarrollar las competencias..."`

##### `section.position`
- **Tipo**: Integer
- **Descripción**: Posición de la sección en el sílabo (1-10)
- **Opcional**: No
- **Ejemplo**: `1`

#### Uso en template:

```jinja2
{% for section in sections %}
{{section.type_label}}

{% if section.content %}
{{section.content}}
{% else %}
[Contenido no disponible]
{% endif %}

{% endfor %}
```

#### Ejemplo completo de un elemento:

```json
{
  "type": "summary",
  "type_label": "Sumilla",
  "content": "La unidad didáctica de Programación Orientada a Objetos proporciona los fundamentos teóricos y prácticos necesarios para el desarrollo de software utilizando el paradigma orientado a objetos. Se abordan conceptos como clases, objetos, herencia, polimorfismo y encapsulamiento.",
  "position": 2
}
```

### `weeks` (Array de Cronograma Semanal)

Array que contiene las semanas del cronograma (hasta 18 semanas). Cada elemento tiene la siguiente estructura:

#### Estructura de cada elemento:

```json
{
  "week_number": 1,
  "week_type": "regular",
  "week_type_label": "Regular",
  "start_date": "15 de marzo de 2024",
  "end_date": "21 de marzo de 2024",
  "capacity_indicator": "Analiza los fundamentos de la POO",
  "learning_session": "Introducción a la POO",
  "content_description": "Conceptos básicos: clases, objetos, atributos y métodos",
  "session_indicators": "Identifica los elementos básicos de la POO",
  "evaluation_instrument": "Práctica calificada"
}
```

#### Campos:

##### `week.week_number`
- **Tipo**: Integer
- **Descripción**: Número de la semana (1-18)
- **Opcional**: No
- **Ejemplo**: `1`

##### `week.week_type`
- **Tipo**: String
- **Descripción**: Tipo de semana (identificador interno)
- **Opcional**: No
- **Valores posibles**:
  - `"regular"` - Semana regular de clases
  - `"recovery_process"` - Semana de recuperación de proceso
  - `"recovery_evaluation"` - Semana de recuperación de evaluación

##### `week.week_type_label`
- **Tipo**: String
- **Descripción**: Etiqueta del tipo de semana en español
- **Opcional**: No
- **Valores posibles**:
  - `"Regular"`
  - `"Recuperación de Proceso"`
  - `"Recuperación de Evaluación"`

##### `week.start_date`
- **Tipo**: String
- **Descripción**: Fecha de inicio de la semana en formato largo (español)
- **Opcional**: No
- **Ejemplo**: `"15 de marzo de 2024"`

##### `week.end_date`
- **Tipo**: String
- **Descripción**: Fecha de fin de la semana en formato largo (español)
- **Opcional**: No
- **Ejemplo**: `"21 de marzo de 2024"`

##### `week.capacity_indicator`
- **Tipo**: String | null
- **Descripción**: Indicador de capacidad a desarrollar en la semana
- **Opcional**: Sí (puede ser null)
- **Ejemplo**: `"Analiza los fundamentos de la programación orientada a objetos"` o `null`

##### `week.learning_session`
- **Tipo**: String | null
- **Descripción**: Título o tema de la sesión de aprendizaje
- **Opcional**: Sí (puede ser null)
- **Ejemplo**: `"Introducción a la POO y sus principios"` o `null`

##### `week.content_description`
- **Tipo**: String | null
- **Descripción**: Descripción detallada del contenido a desarrollar
- **Opcional**: Sí (puede ser null)
- **Ejemplo**: `"Conceptos básicos: clases, objetos, atributos, métodos. Ejemplos prácticos en Java."` o `null`

##### `week.session_indicators`
- **Tipo**: String | null
- **Descripción**: Indicadores de logro específicos de la sesión
- **Opcional**: Sí (puede ser null)
- **Ejemplo**: `"Identifica los elementos básicos de la POO. Define clases y objetos."` o `null`

##### `week.evaluation_instrument`
- **Tipo**: String | null
- **Descripción**: Instrumento de evaluación a aplicar en la semana
- **Opcional**: Sí (puede ser null)
- **Ejemplo**: `"Práctica calificada"`, `"Examen parcial"`, `"Proyecto"` o `null`

#### Uso en template (tabla):

```jinja2
{% for week in weeks %}
| {{week.week_number}} | {{week.week_type_label}} | {{week.start_date}} - {{week.end_date}} | {{week.capacity_indicator}} | {{week.learning_session}} | {{week.content_description}} | {{week.session_indicators}} | {{week.evaluation_instrument}} |
{% endfor %}
```

#### Ejemplo completo de un elemento:

```json
{
  "week_number": 1,
  "week_type": "regular",
  "week_type_label": "Regular",
  "start_date": "15 de marzo de 2024",
  "end_date": "21 de marzo de 2024",
  "capacity_indicator": "Analiza los fundamentos de la programación orientada a objetos aplicando los principios de encapsulamiento y abstracción",
  "learning_session": "Introducción a la POO y sus principios fundamentales",
  "content_description": "Conceptos básicos de POO: clases, objetos, atributos y métodos. Principios de encapsulamiento y abstracción. Ejemplos prácticos en Java.",
  "session_indicators": "Identifica los elementos básicos de la POO. Define clases y objetos correctamente. Aplica encapsulamiento en ejemplos simples.",
  "evaluation_instrument": "Práctica calificada"
}
```

## Manejo de Valores Opcionales

Algunas variables pueden ser `null` o estar vacías. Es importante manejarlas correctamente en el template para evitar errores:

### Variables opcionales:
- `modular_certification_name`
- `capacity`
- `academic_approach`
- `section.content`
- `week.capacity_indicator`
- `week.learning_session`
- `week.content_description`
- `week.session_indicators`
- `week.evaluation_instrument`

### Ejemplo de manejo en template:

```jinja2
{# Variable simple opcional #}
{% if modular_certification_name %}
Módulo: {{modular_certification_name}}
{% endif %}

{# Campo opcional en array #}
{% for section in sections %}
{{section.type_label}}

{% if section.content %}
{{section.content}}
{% else %}
[Contenido pendiente de generación]
{% endif %}
{% endfor %}

{# Múltiples campos opcionales en tabla #}
{% for week in weeks %}
Semana {{week.week_number}}: {{week.start_date}} - {{week.end_date}}
{% if week.learning_session %}
Sesión: {{week.learning_session}}
{% endif %}
{% if week.content_description %}
Contenido: {{week.content_description}}
{% endif %}
{% endfor %}
```

## Notas Importantes

1. **Formato de fechas**: Todas las fechas están en formato largo en español (ej: "15 de marzo de 2024")
2. **Traducciones**: Los valores de enums (modality, week_type) ya vienen traducidos al español
3. **Orden**: Las secciones y semanas vienen ordenadas por su campo `position` y `week_number` respectivamente
4. **Null vs vacío**: Los campos opcionales pueden ser `null` (no definidos) o cadenas vacías `""`
5. **Sintaxis Jinja2**: Usar `{{variable}}` para insertar valores y `{% %}` para lógica (if, for)
6. **Espacios en blanco**: Jinja2 puede generar espacios extra; usar `{%-` y `-%}` para controlarlos si es necesario

## Ejemplo de Uso Completo

```jinja2
SÍLABO

Institución: {{organization_name}}
Programa: {{academic_program_name}}
Plan Curricular: {{curriculum_plan_name}}
{% if modular_certification_name %}
Módulo: {{modular_certification_name}}
{% endif %}

UNIDAD DIDÁCTICA
Nombre: {{didactic_unit_name}}
Código: {{full_code}}
Créditos: {{total_credits}} ({{theoretical_credits}} teóricos, {{practical_credits}} prácticos)
Horas: {{total_hours}} ({{theoretical_hours}} teóricas, {{practical_hours}} prácticas)

INFORMACIÓN DEL CURSO
Período: {{academic_period_name}}
Modalidad: {{modality}}
Turno: {{shift}}
{% if capacity %}
Capacidad: {{capacity}} estudiantes
{% endif %}
Fecha de inicio: {{start_date}}

INSTRUCTOR
Nombre: {{instructor_name}}
Email: {{instructor_email}}

{% if academic_approach %}
ENFOQUE ACADÉMICO
{{academic_approach}}
{% endif %}

CONTENIDO DEL SÍLABO

{% for section in sections %}
{{section.type_label}}
{% if section.content %}
{{section.content}}
{% endif %}

{% endfor %}

CRONOGRAMA SEMANAL

{% for week in weeks %}
Semana {{week.week_number}} ({{week.week_type_label}})
Fechas: {{week.start_date}} - {{week.end_date}}
{% if week.capacity_indicator %}
Capacidad: {{week.capacity_indicator}}
{% endif %}
{% if week.learning_session %}
Sesión: {{week.learning_session}}
{% endif %}
{% if week.content_description %}
Contenido: {{week.content_description}}
{% endif %}
{% if week.session_indicators %}
Indicadores: {{week.session_indicators}}
{% endif %}
{% if week.evaluation_instrument %}
Evaluación: {{week.evaluation_instrument}}
{% endif %}

{% endfor %}
```
