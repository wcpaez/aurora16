**INTENT ID:** INT-019
**CATEGORÍA:** Nueva funcionalidad
**NOMBRE DEL INTENT:** Información general en sesión de aprendizaje

## NECESIDAD / PROBLEMA

En la vista /app/courses/91/weeks/295/learning_session no se está registrando ni mostrando correctamente la primera sección de la sesión de aprendizaje. La sección debe corresponder a Información general y mantener el mismo estilo visual y estructura de tabla usado en el sílabo en /app/courses/91/syllabus.

## OBJETIVO DEL INTENT

Corregir la sección inicial de la sesión de aprendizaje para que muestre la tabla de Información general con el mismo estilo del sílabo, obteniendo todos los datos desde las relaciones existentes en la base de datos.

## ALCANCE

- Mostrar en la sesión de aprendizaje una sección I. INFORMACIÓN GENERAL.
- Replicar el estilo visual de tabla utilizado en el sílabo.
- Poblar los campos usando relaciones reales de base de datos.
- Incluir, como mínimo, los siguientes datos cuando existan:
  - Programa de estudios
  - Módulo formativo
  - Competencia del módulo
  - Competencia para la empleabilidad
  - Unidad didáctica
  - Periodo lectivo
  - Periodo académico
  - Capacidad de la unidad didáctica
  - Indicador de logro de la capacidad
  - Indicador de logro vinculado a la sesión de aprendizaje
  - Sesión de aprendizaje
  - Fechas de desarrollo
  - Tipo de actividad
  - Horas de dedicación pedagógica
  - Docente responsable
- Asegurar que el contenido se presente con formato equivalente al ejemplo funcional compartido.

## NO INCLUYE

- Rediseño del sílabo.
- Cambios en la estructura de datos de negocio, salvo que sean mínimos para resolver el mapeo.
- Nuevas reglas funcionales fuera de la sección Información general.
- Cambios en otras secciones de la sesión de aprendizaje.

## CRITERIOS DE ACEPTACIÓN

- En /app/courses/:course_id/weeks/:week_id/learning_session se visualiza la sección I. INFORMACIÓN GENERAL.
- La tabla respeta el mismo estilo visual del sílabo en /app/courses/:course_id/syllabus.
- Los datos se obtienen desde relaciones existentes en la base de datos, sin valores hardcodeados.
- La información mostrada corresponde a la sesión de aprendizaje seleccionada.
- Las fechas de desarrollo se muestran correctamente formateadas.
- El tipo de actividad y las horas pedagógicas se muestran en el formato esperado.
- El docente responsable se muestra correctamente cuando exista relación disponible.

## EVIDENCIA ESPERADA

- Captura de pantalla de la sección Información general en sesión de aprendizaje.
- Validación visual comparativa con la tabla del sílabo.
- Evidencia de que los datos provienen de relaciones de base de datos.
- PR o commit con la corrección implementada.

## NOTAS TÉCNICAS

- Tomar como referencia directa el bloque de Información general existente en /app/courses/91/syllabus.
- Reutilizar, si es posible, el mismo componente, partial o patrón de renderizado usado en sílabo para mantener consistencia.
- Revisar el mapeo de relaciones entre curso, módulo, unidad didáctica, sesión de aprendizaje, indicadores, docente y periodos académicos.
- Evitar duplicar lógica si ya existe una fuente consolidada de datos para el sílabo.
- Validar manejo de campos nulos o relaciones incompletas.
- Quedan por precisar dos cosas: cuál es la relación exacta desde learning_session para obtener el indicador de logro vinculado a la sesión, y si el tipo de actividad ya existe normalizado en base de datos o debe derivarse desde otro campo.
