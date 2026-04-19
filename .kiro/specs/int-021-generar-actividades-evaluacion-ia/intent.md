**INTENT ID:** INT-021

**CATEGORÍA:** NUEVA CAPACIDAD

**NOMBRE DEL INTENT:** Generar actividades de evaluación con IA

## NECESIDAD / PROBLEMA

Actualmente la sesión de aprendizaje ya permite generar con IA la sección de secuencia didáctica, pero no la sección de actividades de evaluación. Esto genera trabajo manual y rompe la consistencia del flujo existente. Se requiere habilitar esta generación usando la misma lógica ya implementada, basándose en la información del sílabo y la semana, con salida simple en formato tabla.

## OBJETIVO DEL INTENT

Permitir generar con IA la sección de actividades de evaluación en la sesión de aprendizaje, usando el flujo ya implementado para secuencia didáctica, incluyendo regeneración completa de la sección y actualización en tiempo real.

## ALCANCE

- Agregar generación con IA para la sección "Actividades de evaluación".
- Generar la salida en formato tabla.
- Basar la generación en la información disponible en el sílabo y la semana.
- Reutilizar el comportamiento ya implementado en secuencia didáctica.
- Permitir regenerar toda la sección mediante texto, sin edición manual por filas.
- Soportar actualización usando Action Cable.
- Reutilizar el job existente que ya genera un prompt simple.

## NO INCLUYE

- Edición manual de filas dentro de la tabla.
- Regeneración parcial por fila o por celda.
- Cambios en otras secciones de la sesión de aprendizaje.
- Rediseño del flujo actual de generación.
- Cambios en la fuente de datos fuera de sílabo y semana.

## CRITERIOS DE ACEPTACIÓN

- Desde la sesión de aprendizaje se puede generar con IA la sección "Actividades de evaluación".
- La sección generada se muestra en formato tabla.
- La generación toma como base el sílabo y la semana, igual que la lógica existente.
- La estructura generada mantiene un formato simple con campos como: indicador de logro, técnicas, instrumentos, peso o porcentaje y momento.
- Se puede regenerar toda la sección mediante texto, siguiendo el comportamiento actual de secuencia didáctica.
- No existe edición manual por filas; la regeneración reemplaza toda la sección.
- La actualización del contenido generado se refleja mediante Action Cable.
- El proceso reutiliza el job ya existente y un prompt simple adaptado para esta sección.

## EVIDENCIA ESPERADA

- Sección "Actividades de evaluación" disponible en la sesión de aprendizaje.
- Tabla generada automáticamente con contenido coherente según sílabo y semana.
- Regeneración completa de la sección funcionando desde texto de entrada.
- Evidencia de reemplazo total de la sección al regenerar.
- Evidencia de actualización en tiempo real vía Action Cable.

## NOTAS TÉCNICAS

- Basarse en la implementación existente de secuencia didáctica.
- Reutilizar el job actual que ya construye un prompt simple.
- Adaptar el prompt para generar exclusivamente la sección de actividades de evaluación.
- Mantener el patrón actual de regeneración completa de sección.
- La salida debe ser estable y simple para renderizarse como tabla.
- No considerar edición manual de filas, ya que toda actualización ocurre por regeneración completa.
