**INTENT ID:** INT-024
**CATEGORÍA:** NUEVA FUNCIONALIDAD
**NOMBRE DEL INTENT:** Aprobar sesión de aprendizaje y generar Word

## NECESIDAD / PROBLEMA
Actualmente el flujo de aprobación que existe en sílabus no está disponible en sesión de aprendizaje. Esto genera inconsistencia entre módulos y deja incompleto el ciclo de validación final del contenido. Además, una vez aprobada la sesión, se requiere cerrar su edición y evitar nuevas regeneraciones para preservar la versión final aprobada.

## OBJETIVO DEL INTENT
Implementar en sesión de aprendizaje la funcionalidad de aprobar, manteniendo los mismos estados, patrón de interacción y lógica utilizada en sílabus, ejecutando el work correspondiente y habilitando la generación de Word como parte del flujo final.

## ALCANCE
- Replicar en sesión de aprendizaje el patrón de aprobación existente en sílabus, incluyendo estados equivalentes, invocación del work asociado y comportamiento posterior de bloqueo.
- Una vez aprobada la sesión de aprendizaje, debe quedar deshabilitada la edición y la regeneración de secciones.
- Incluir la generación de Word al finalizar la aprobación, siguiendo el mismo patrón funcional definido para este flujo.

## NO INCLUYE
- Rediseño del flujo de aprobación de sílabus.
- Cambios en los estados actualmente usados por sílabus.
- Edición posterior de una sesión aprobada.
- Nuevas variantes de exportación distintas a Word.
- Cambios en reglas de negocio fuera del patrón ya existente en sílabus.

## CRITERIOS DE ACEPTACIÓN
- En sesión de aprendizaje existe la funcionalidad de aprobar siguiendo el mismo patrón de sílabus.
- Los estados del flujo son equivalentes a los usados en sílabus.
- La aprobación ejecuta el work correspondiente.
- Al finalizar la aprobación se genera el Word según el flujo definido.
- Una sesión aprobada ya no puede editarse.
- Una sesión aprobada ya no puede volver a regenerarse, ni completa ni por secciones.
- El comportamiento mantiene consistencia visual y funcional con sílabus.

## EVIDENCIA ESPERADA
Capturas o video del flujo de aprobación en sesión de aprendizaje, evidencia de ejecución del work, generación exitosa del Word y validación de que la sesión aprobada queda bloqueada para edición y regeneración.

## NOTAS TÉCNICAS
Tomar como referencia directa la implementación de aprobación en sílabus para replicar estados, interacción e integración con el work. Asegurar que el estado aprobado bloquee acciones de edición y regeneración en UI y backend. Validar el punto exacto del flujo en que se dispara la generación de Word y cómo se expone al usuario, manteniendo consistencia con el patrón existente.
