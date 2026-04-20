# Intent Document

**INTENT ID:** INT-022

**CATEGORÍA:** NUEVA CAPACIDAD

**NOMBRE DEL INTENT:** Generar lista de cotejo con IA

## NECESIDAD / PROBLEMA

Actualmente se generan con IA secciones como actividades de evaluación y secuencia didáctica, pero no existe una generación equivalente para la lista de cotejo. Esto obliga a construir esa sección manualmente y rompe la consistencia entre secciones del recurso.

## OBJETIVO DEL INTENT

Incorporar la generación de la sección "Lista de cotejo" mediante IA, siguiendo el mismo patrón de las otras secciones, permitiendo regenerar únicamente esa sección y asegurando congruencia con el contenido pedagógico ya generado.

## ALCANCE

- Generar una lista de cotejo con IA usando como referencia las demás secciones del recurso y una plantilla base
- La salida debe mantener estructura evaluativa coherente con la sesión, indicador de logro, actividad de evaluación y secuencia didáctica
- Debe permitir regenerar solo la sección "Lista de cotejo" sin afectar las demás secciones

## NO INCLUYE

- Cambios al flujo de generación de otras secciones
- Modificación manual asistida criterio por criterio
- Rediseño del formato general de evaluación fuera de la sección de lista de cotejo
- Generación de rúbricas u otros instrumentos distintos a lista de cotejo

## CRITERIOS DE ACEPTACIÓN

- El sistema genera una sección de "Lista de cotejo" mediante IA
- La sección sigue el mismo patrón funcional y de experiencia que actividades de evaluación y secuencia didáctica
- El usuario puede regenerar únicamente la lista de cotejo sin regenerar las demás secciones
- El contenido generado es congruente con las otras secciones del documento
- La estructura de la lista toma como base el formato real proporcionado
- La lista incluye criterios de evaluación relevantes al indicador de logro o propósito de la sesión
- La distribución de puntajes es coherente con la escala definida en la sesión, cuando aplique
- La salida generada es clara, utilizable y lista para presentarse o editarse

## EVIDENCIA ESPERADA

- Vista o respuesta generada con la sección "Lista de cotejo"
- Opción visible o endpoint para regenerar solo esa sección
- Caso de prueba donde la lista generada mantenga coherencia con actividades de evaluación y secuencia didáctica
- Ejemplo basado en la plantilla de lista de cotejo proporcionada

## NOTAS TÉCNICAS

- Usar la lista de cotejo real como referencia de estructura y tono
- La IA debe apoyarse en el contexto ya generado de las otras secciones para asegurar consistencia
- Considerar que la regeneración sea aislada por sección
- Definir si la salida será tabular, texto estructurado o ambos
- Validar compatibilidad con el mecanismo actual de generación/regeneración por sección
