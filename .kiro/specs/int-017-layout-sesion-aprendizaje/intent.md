**INTENT ID:** INT-017
**CATEGORÍA:** UX/UI
**NOMBRE DEL INTENT:** Layout para sesión de aprendizaje

## NECESIDAD / PROBLEMA
En /app/courses/89, luego de generar el syllabus, actualmente se visualizan las semanas, pero no está definida la navegación ni el layout UX/UI para gestionar la sesión de aprendizaje asociada a cada semana. Se requiere diseñar cómo el usuario entra, visualiza el estado, revisa un resumen aprobado y ve un placeholder cuando la sesión aún está en desarrollo.

## OBJETIVO DEL INTENT
Definir la navegación, rutas y estructura visual mínima para la experiencia de sesión de aprendizaje dentro del curso, considerando su relación con las semanas del syllabus y separando claramente esta experiencia de la futura generación con AI y exportación a Word.

## ALCANCE
- Definir la navegación desde la vista de semanas en /app/courses/:id.
- Definir la ruta o rutas UX/UI para acceder al detalle de una sesión de aprendizaje por semana.
- Definir el layout de estado cuando la sesión:
  - aún no existe,
  - está en desarrollo,
  - ya fue generada y aprobada.
- Definir el resumen visual que se mostrará en /app/courses/:id después de aprobar una sesión de aprendizaje.
- Definir la estructura visual base de la página de sesión de aprendizaje con secciones resumidas:
  - Información general
  - Secuencia didáctica
  - Actividades de evaluación
  - Lista de cotejo
- Definir placeholders, jerarquía visual y bloques de contenido esperados para cada sección.
- Definir cómo se representa visualmente que la generación y exportación Word ocurren en otra pantalla.

## NO INCLUYE
- Lógica de negocio.
- Generación con AI de la sesión de aprendizaje.
- Exportación o generación de Word.
- Persistencia de datos.
- Validaciones backend/frontend.
- Reglas de aprobación.
- Implementación funcional de formularios o acciones.

## CRITERIOS DE ACEPTACIÓN
- Existe una definición clara de navegación desde semanas hacia la sesión de aprendizaje.
- Existe una propuesta de rutas consistente con la estructura actual de /app/courses/:id.
- La vista del curso muestra un estado visible cuando la sesión de aprendizaje está en desarrollo.
- La vista del curso muestra un resumen claro cuando la sesión ya fue generada y aprobada.
- La página de sesión de aprendizaje tiene una estructura UX/UI definida y separada por bloques de contenido.
- La propuesta distingue explícitamente entre:
  - vista resumen dentro del curso,
  - vista detallada de la sesión,
  - futura pantalla de generación AI / Word.
- El alcance deja claro que este intent solo cubre UX/UI y no lógica.

## EVIDENCIA ESPERADA
- Wireframe o mockup de la navegación y layout.
- Definición de rutas propuestas.
- Vista resumen en /app/courses/:id con estado placeholder y estado aprobado.
- Vista detallada de sesión de aprendizaje con estructura de secciones.
- Criterio visual para identificar estado: pendiente, en desarrollo, aprobado.

## NOTAS TÉCNICAS
- Ruta base actual considerada: /app/courses/:id.
- Se recomienda modelar la sesión de aprendizaje como entidad asociada a una semana del syllabus.
- Posible ruta de detalle UX/UI: /app/courses/:id/weeks/:weekId/learning-session.
- En la vista del curso, cada semana debería exponer una acción o acceso claro a su sesión de aprendizaje.
- Cuando la sesión esté "en desarrollo", debe mostrarse un placeholder informativo en el resumen dentro del curso.
- Cuando la sesión esté "aprobada", debe mostrarse una tarjeta/resumen con acceso al detalle.
- La generación AI y el Word deben quedar visualmente referenciados como flujo posterior o pantalla separada, sin resolver en este intent.
