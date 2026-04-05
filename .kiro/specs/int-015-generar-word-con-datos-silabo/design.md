# Design Document

## Overview

Esta funcionalidad implementa la generación real de documentos Word para sílabos usando templates parametrizables. El sistema ya cuenta con la infraestructura básica (job, script Python, integración con Active Storage), pero actualmente genera documentos dummy. Esta implementación conectará los datos reales del sílabo con un template Word usando la librería docxtpl (Jinja2 para Word).

**Decisiones clave:**
- Reutilizar el método `Syllabus#to_document_data` existente que ya serializa todos los datos necesarios
- Mantener el flujo actual: botón "Aprobar sílabo" → `GenerateSyllabusDocumentJob` → script Python
- Usar docxtpl con sintaxis Jinja2 para templates flexibles y mantenibles
- Crear un template base de referencia que las organizaciones pueden personalizar
- Documentar el contrato de datos para facilitar la creación de templates personalizados

## Architecture

### Flujo de Generación de Documentos

```
[Usuario hace clic en "Aprobar sílabo"]
         ↓
[SyllabusController#finalize]
  - Valida que existe template en Organization
  - Marca syllabus como finalized
  - Encola GenerateSyllabusDocumentJob
         ↓
[GenerateSyllabusDocumentJob]
  - Descarga template de Organization (Active Storage)
  - Serializa datos con Syllabus#to_document_data
  - Escribe JSON temporal con datos
  - Ejecuta script Python con 3 argumentos:
    * template_path
    * data_json_path
    * output_path
  - Si éxito: adjunta documento generado al Syllabus
  - Si falla: registra error y notifica usuario
  - Limpia archivos temporales
         ↓
[generate_syllabus_document.py]
  - Carga template con DocxTemplate
  - Lee datos JSON
  - Renderiza template con context
  - Guarda documento generado
         ↓
[Documento Word generado y disponible para descarga]
```

### Componentes Involucrados

```
┌─────────────────────────────────────────────────────────────┐
│                    Vista Web (show.html.erb)                │
│  - Muestra sílabo con todas las secciones                   │
│  - Botón "Aprobar sílabo" (solo en draft)                   │
└─────────────────────────────────────────────────────────────┘
                            ↓
┌─────────────────────────────────────────────────────────────┐
│              Modelo Syllabus (syllabus.rb)                  │
│  - to_document_data: serializa todos los datos              │
│  - finalize!: marca como finalized                          │
│  - generated_document: Active Storage attachment            │
└─────────────────────────────────────────────────────────────┘
                            ↓
┌─────────────────────────────────────────────────────────────┐
│      Job (generate_syllabus_document_job.rb)                │
│  - Descarga template de Organization                        │
│  - Crea archivos temporales                                 │
│  - Ejecuta script Python                                    │
│  - Adjunta documento generado                               │
└─────────────────────────────────────────────────────────────┘
                            ↓
┌─────────────────────────────────────────────────────────────┐
│      Script Python (generate_syllabus_document.py)          │
│  - Usa docxtpl para renderizar template                    │
│  - Procesa variables simples y loops                        │
│  - Genera documento Word final                              │
└─────────────────────────────────────────────────────────────┘
                            ↓
┌─────────────────────────────────────────────────────────────┐
│         Template Word (syllabus_template.docx)              │
│  - Almacenado en Organization (Active Storage)              │
│  - Variables Jinja2: {{variable}}                           │
│  - Loops: {% for item in items %}...{% endfor %}           │
└─────────────────────────────────────────────────────────────┘
```

## Components and Interfaces

### 1. Modelo Syllabus

**Método existente a utilizar:**
```ruby
def to_document_data
  {
    # Información de organización y programa
    organization_name: String,
    academic_program_name: String,
    curriculum_plan_name: String,
    modular_certification_name: String | nil,

    # Información de unidad didáctica
    didactic_unit_name: String,
    didactic_unit_code: String,
    theoretical_credits: Integer,
    practical_credits: Integer,
    total_credits: Integer,
    theoretical_hours: Integer,
    practical_hours: Integer,
    total_hours: Integer,

    # Información de oferta de curso
    section_code: String,
    full_code: String,
    modality: String (traducido),
    capacity: Integer | nil,

    # Información del instructor
    instructor_name: String,
    instructor_email: String,
    shift: String,

    # Metadata del sílabo
    start_date: String (formato largo),
    academic_period_name: String,
    academic_approach: String | nil,

    # Secciones del sílabo (array)
    sections: [
      {
        type: String,
        type_label: String (traducido),
        content: String | nil,
        position: Integer
      }
    ],

    # Cronograma semanal (array)
    weeks: [
      {
        week_number: Integer,
        week_type: String,
        week_type_label: String (traducido),
        start_date: String (formato largo),
        end_date: String (formato largo),
        capacity_indicator: String | nil,
        learning_session: String | nil,
        content_description: String | nil,
        session_indicators: String | nil,
        evaluation_instrument: String | nil
      }
    ]
  }
end
```

**Cambios necesarios:** Ninguno. El método ya existe y serializa todos los datos necesarios.

### 2. Template Word

**Estructura del template:**

El template será un archivo .docx con la siguiente estructura de variables Jinja2:

**Variables simples:**
```
{{organization_name}}
{{academic_program_name}}
{{didactic_unit_name}}
{{didactic_unit_code}}
{{theoretical_credits}}
{{practical_credits}}
{{total_credits}}
{{theoretical_hours}}
{{practical_hours}}
{{total_hours}}
{{section_code}}
{{full_code}}
{{modality}}
{{capacity}}
{{instructor_name}}
{{instructor_email}}
{{shift}}
{{start_date}}
{{academic_period_name}}
{{academic_approach}}
```

**Loops para secciones:**
```jinja2
{% for section in sections %}
{{section.type_label}}
{{section.content}}
{% endfor %}
```

**Loops para cronograma:**
```jinja2
{% for week in weeks %}
{{week.week_number}}
{{week.week_type_label}}
{{week.start_date}} - {{week.end_date}}
{{week.capacity_indicator}}
{{week.learning_session}}
{{week.content_description}}
{{week.session_indicators}}
{{week.evaluation_instrument}}
{% endfor %}
```

**Manejo de valores opcionales:**
```jinja2
{% if modular_certification_name %}
Módulo: {{modular_certification_name}}
{% endif %}

{% if capacity %}
Capacidad: {{capacity}} estudiantes
{% endif %}
```

### 3. Script Python

**Cambios necesarios:** Ninguno. El script ya está implementado correctamente y usa docxtpl.

**Funcionamiento actual:**
1. Recibe 3 argumentos: template_path, data_json_path, output_path
2. Carga el template con `DocxTemplate(template_path)`
3. Lee el JSON con los datos
4. Renderiza con `doc.render(context)`
5. Guarda el documento con `doc.save(output_path)`

### 4. Job GenerateSyllabusDocumentJob

**Cambios necesarios:** Ninguno. El job ya está implementado correctamente.

**Flujo actual:**
1. Verifica que Organization tenga template
2. Descarga template a archivo temporal
3. Serializa datos con `syllabus.to_document_data`
4. Escribe JSON temporal
5. Ejecuta script Python con Open3.capture3
6. Si éxito: adjunta documento al Syllabus
7. Si falla: registra error y notifica
8. Limpia archivos temporales

## Data Models

No se requieren cambios en los modelos. Todos los datos necesarios ya están disponibles:

- **Syllabus**: tiene `to_document_data` y `generated_document` attachment
- **Organization**: tiene `syllabus_template` attachment
- **SyllabusSection**: 10 tipos de secciones con content
- **SyllabusWeek**: cronograma con todos los campos necesarios

## Error Handling

### Errores Contemplados

1. **Organization sin template:**
   - Validado en `SyllabusController#finalize` antes de encolar job
   - Mensaje: "app.syllabus.no_template_error"

2. **Fallo en script Python:**
   - Capturado en job con `status.success?`
   - Registrado en logs con stderr
   - Notificación al usuario: "app.syllabus.document_generation_failed"

3. **Archivo generado vacío o inexistente:**
   - Validado con `File.exist?` y `File.size > 0`
   - Registrado en logs con detalles
   - Notificación al usuario de fallo

4. **Valores faltantes en template:**
   - Manejado por Jinja2 con bloques `{% if %}`
   - Variables undefined se renderizan como cadena vacía
   - No rompe la generación del documento

5. **Template corrupto o inválido:**
   - Capturado por docxtpl como excepción
   - Registrado en stderr del script Python
   - Propagado al job como fallo

### Estrategia de Recuperación

- Todos los errores se registran en logs de Rails
- Usuario recibe notificación toast con mensaje de error
- Syllabus permanece en estado `finalized` (no se revierte)
- Usuario puede intentar regenerar descargando nuevo template
- Archivos temporales siempre se limpian (ensure block)

## Testing Strategy

### Pruebas Manuales Requeridas

1. **Generación exitosa:**
   - Crear sílabo completo con todas las secciones
   - Aprobar sílabo
   - Verificar que documento se genera y descarga correctamente
   - Validar que contenido coincide con vista web

2. **Valores opcionales:**
   - Crear sílabo sin modular_certification
   - Crear sílabo sin capacity
   - Verificar que documento se genera sin errores

3. **Secciones vacías:**
   - Crear sílabo con algunas secciones sin content
   - Verificar que documento se genera correctamente

4. **Error sin template:**
   - Intentar aprobar sílabo en organización sin template
   - Verificar mensaje de error apropiado

5. **Template inválido:**
   - Subir template corrupto
   - Verificar que error se maneja correctamente

### Pruebas Automatizadas (Opcionales)

- Unit test para `Syllabus#to_document_data` verificando estructura
- Integration test para job con template mock
- Request test para flujo completo de finalización

## Dependencies

### Existentes (ya instaladas)

- **docxtpl**: Librería Python para templates Word (ya en requirements.txt)
- **python3**: Runtime Python (ya disponible en sistema)
- **Active Storage**: Para almacenar templates y documentos generados
- **Solid Queue**: Para jobs en background

### Nuevas

Ninguna. Todas las dependencias necesarias ya están instaladas y funcionando.

## Documentation Structure

### 1. Template Variables Reference

Crear documento `docs/SYLLABUS_TEMPLATE_VARIABLES.md` con:
- Lista completa de variables disponibles
- Tipo de dato de cada variable
- Ejemplo de uso en template
- Variables opcionales (pueden ser nil)

### 2. Template Creation Guide

Crear documento `docs/SYLLABUS_TEMPLATE_GUIDE.md` con:
- Cómo crear un template Word base
- Sintaxis Jinja2 para variables y loops
- Ejemplos de secciones comunes
- Cómo manejar valores opcionales
- Cómo probar el template

### 3. Sample Template

Crear archivo `docs/templates/syllabus_template_sample.docx` con:
- Estructura completa de un sílabo
- Todas las variables correctamente colocadas
- Loops para sections y weeks
- Formato profesional y limpio
- Listo para usar como base

## Implementation Phases

### Fase 1: Crear Template Base
- Diseñar estructura del documento Word
- Insertar todas las variables necesarias
- Crear loops para sections y weeks
- Probar sintaxis Jinja2

### Fase 2: Documentación
- Crear SYLLABUS_TEMPLATE_VARIABLES.md
- Crear SYLLABUS_TEMPLATE_GUIDE.md
- Documentar ejemplos de uso

### Fase 3: Pruebas y Validación
- Subir template a una organización de prueba
- Generar sílabo completo
- Aprobar y verificar documento generado
- Validar contenido contra vista web
- Probar casos edge (valores faltantes, secciones vacías)

### Fase 4: Refinamiento
- Ajustar formato del template según feedback
- Mejorar manejo de valores opcionales
- Optimizar layout y estilos

## Rationale for Key Decisions

### 1. Reutilizar `to_document_data` existente

**Decisión:** No modificar el método, usarlo tal cual está.

**Razón:** El método ya serializa todos los datos necesarios en el formato correcto. Está bien probado y en uso. Modificarlo podría introducir bugs en otras partes del sistema.

### 2. Mantener infraestructura actual

**Decisión:** No cambiar el job ni el script Python.

**Razón:** La infraestructura actual es sólida: maneja errores correctamente, limpia archivos temporales, notifica al usuario. Solo necesitamos crear el template, no reinventar la rueda.

### 3. Usar docxtpl con Jinja2

**Decisión:** Continuar usando docxtpl en lugar de otras librerías.

**Razón:** docxtpl es la librería estándar para templates Word en Python. Usa sintaxis Jinja2 que es familiar para desarrolladores. Es mantenida activamente y bien documentada.

### 4. Template por organización

**Decisión:** Cada organización puede tener su propio template personalizado.

**Razón:** Diferentes instituciones tienen diferentes formatos y requisitos para sílabos. Permitir personalización da flexibilidad sin cambiar código.

### 5. Documentación exhaustiva

**Decisión:** Crear guías detalladas y template de ejemplo.

**Razón:** Los administradores de organizaciones necesitan poder crear y mantener sus propios templates sin soporte técnico constante. Buena documentación reduce fricción y tickets de soporte.

### 6. No validar template antes de usar

**Decisión:** No implementar validación de sintaxis del template al subirlo.

**Razón:** La validación de templates Word es compleja y propensa a falsos positivos. Es mejor dejar que docxtpl maneje errores en tiempo de generación, donde ya tenemos manejo de errores robusto.

### 7. Mantener sílabo en finalized aunque falle generación

**Decisión:** No revertir estado del sílabo si falla la generación del documento.

**Razón:** La finalización del sílabo es una decisión del docente sobre el contenido, independiente de la generación del documento. Si falla, el docente puede corregir el template y regenerar sin perder el estado de aprobación.
