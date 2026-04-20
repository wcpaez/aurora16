**INTENT ID:** INT-023
**CATEGORÍA:** NUEVA FUNCIONALIDAD
**NOMBRE DEL INTENT:** Regenerar toda la sesión de aprendizaje con IA

## NECESIDAD / PROBLEMA
Actualmente el patrón de "Regenerar" existe en /app/courses/92/syllabus, pero no está disponible de la misma forma en la vista de sesión de aprendizaje. Esto genera inconsistencia en la experiencia y limita la reutilización del flujo ya conocido por el usuario.

## OBJETIVO DEL INTENT
Incorporar en sesión de aprendizaje la acción "Regenerar sesión de aprendizaje" en la misma ubicación visual y siguiendo el mismo patrón usado en sílabo.

## ALCANCE
- Agregar la opción "Regenerar sesión de aprendizaje" en la vista de sesión de aprendizaje, ubicada en el mismo lugar donde aparece "Regenerar" en sílabo.
- Reutilizar el patrón de interacción, naming y comportamiento visual ya implementado en /app/courses/92/syllabus.

## NO INCLUYE
- Rediseño del flujo de regeneración.
- Cambios funcionales al patrón actual de sílabo.
- Nuevos prompts, reglas de negocio o variaciones de UX distintas al comportamiento ya existente.

## CRITERIOS DE ACEPTACIÓN
- En sesión de aprendizaje se muestra la acción "Regenerar sesión de aprendizaje".
- La acción aparece en la misma ubicación relativa que "Regenerar" en sílabo.
- El patrón visual e interacción siguen la referencia de /app/courses/92/syllabus.
- La acción permite regenerar toda la sesión de aprendizaje con IA.
- No se afecta el comportamiento actual de regeneración en sílabo.

## EVIDENCIA ESPERADA
Capturas o video mostrando la acción visible en sesión de aprendizaje, comparación con la ubicación/patrón en sílabo y evidencia de una regeneración ejecutada correctamente.

## NOTAS TÉCNICAS
Tomar como referencia directa la implementación existente de "Regenerar silabo" en /app/courses/92/syllabus. Mantener consistencia en ubicación, texto y patrón de interacción. Validar reutilización de componentes o lógica existente donde aplique.
