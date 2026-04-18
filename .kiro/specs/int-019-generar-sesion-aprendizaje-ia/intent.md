**INTENT ID:** INT-019
**CATEGORÍA:** NUEVA funcionalidad
**NOMBRE DEL INTENT:** Generar sesión de aprendizaje con IA

## NECESIDAD / PROBLEMA
En app/courses/:course_id, dentro del week card, actualmente la sección de Sesión de Aprendizaje muestra estados y acceso manual mediante textos como "Sesión de Aprendizaje", "En desarrollo" y "Ver sesión".

Se requiere incorporar un flujo equivalente al de Syllabus con IA, para permitir generar automáticamente una sesión de aprendizaje usando IA. La referencia funcional y técnica debe ser el comportamiento real de syllabus, especialmente en la forma en que se construye, actualiza y modifica el contenido.

En syllabus, la edición no ocurre como edición libre de texto, sino mediante regeneración de secciones. Por lo tanto, Learning Session debe basarse en ese mismo patrón: generación inicial del documento y modificación posterior únicamente a través de regeneración por secciones, enviando una instrucción textual para ajustar una sección específica.

La solución también debe considerar que los datos de organización y los datos base del syllabus no deben definirse manualmente en el prompt, sino obtenerse desde el curso que ya tiene syllabus asociado.

## OBJETIVO DEL INTENT
Habilitar la generación automática de una Sesión de Aprendizaje desde el week card, mediante un botón "Generar Sesión de Aprendizaje" con identidad visual AI, redirigiendo a /weeks/:weekId/learning_session, y utilizando un flujo muy similar al de syllabus para:
- generación inicial con IA,
- renderizado del contenido por secciones,
- regeneración de secciones mediante instrucción textual,
- persistencia,
- y actualización en tiempo real con Action Cable.

## ALCANCE
- Agregar en el week card un botón "Generar Sesión de Aprendizaje" con estilo visual AI.
- Reemplazar los elementos actuales:
  - "Sesión de Aprendizaje"
  - "En desarrollo"
  - "Ver sesión"
- Redirigir al usuario a /weeks/:weekId/learning_session.
- Implementar en esa vista un flujo análogo al de /app/courses/:course_id/syllabus, tomando como base el comportamiento real existente para:
  - generación con IA,
  - visualización de contenido,
  - regeneración de secciones,
  - persistencia,
  - misma forma de presentar la data,
  - actualización en tiempo real con Action Cable.
- Generar el contenido de la sesión de aprendizaje tomando como base:
  - la información del curso,
  - el syllabus ya existente del curso,
  - y la estructura esperada del documento institucional de sesión de aprendizaje.
- Soportar como secciones mínimas:
  - I. Información general
  - II. Secuencia didáctica
    - Inicio
    - Proceso
    - Cierre
  - III. Actividad de evaluación
    - Instrumento de evaluación según corresponda
- Permitir regenerar una sección específica enviando una instrucción textual, de forma equivalente a syllabus.
- Documentar en el intent un prompt genérico, desacoplado de datos específicos de una institución concreta, para que el contexto variable se resuelva desde los datos del curso y del syllabus.

## NO INCLUYE
- Edición libre manual del contenido generado.
- Rediseño del flujo actual de syllabus.
- Cambios funcionales fuera del week card y de la vista /weeks/:weekId/learning_session.
- Definición pedagógica nueva distinta a la estructura institucional ya esperada para una sesión de aprendizaje.
- Automatizaciones adicionales no presentes en el flujo actual de syllabus.
- Carga manual de datos de organización o del syllabus dentro del prompt.
- Nuevos mecanismos de sincronización distintos al patrón ya usado en syllabus.

## CRITERIOS DE ACEPTACIÓN
- En el week card aparece el botón "Generar Sesión de Aprendizaje" con estilo visual AI.
- El botón reemplaza correctamente los textos y acciones actuales de sesión.
- Al hacer clic, navega a /weeks/:weekId/learning_session.
- La vista de learning session replica el mismo patrón UX/UI y funcional de syllabus respecto a generación, visualización por secciones, regeneración y estados.
- La IA genera contenido completo de la sesión siguiendo una estructura institucional de sesión de aprendizaje.
- La generación usa como contexto los datos del curso y el syllabus asociado, sin requerir hardcodear datos institucionales específicos en el prompt.
- El contenido no se edita manualmente en modo libre; las modificaciones se realizan mediante regeneración de secciones, igual que en syllabus.
- El usuario puede regenerar una sección específica ingresando una instrucción textual, igual que en syllabus.
- La actualización del contenido generado y regenerado se refleja en tiempo real mediante Action Cable, igual que syllabus.
- La generación contempla como mínimo:
  - información general de la sesión,
  - secuencia didáctica,
  - actividad de evaluación,
  - e instrumento de evaluación.
- El prompt usado para IA queda documentado en versión genérica, orientada a la estructura esperada y no a una institución fija.
- El modelado de datos permite una estructura serializable y compatible con reutilización del flujo actual.

## EVIDENCIA ESPERADA
- Captura o demo del week card con el nuevo botón.
- Captura o demo de navegación a /weeks/:weekId/learning_session.
- Ejemplo de sesión generada con IA.
- Evidencia de regeneración de una sección específica mediante instrucción textual.
- Evidencia de actualización en tiempo real con Action Cable.
- Prompt/base de generación documentado en versión genérica.
- Evidencia de que el contexto usado proviene del curso y del syllabus asociado.

## NOTAS TÉCNICAS
- El comportamiento debe ser análogo a syllabus, reutilizando en lo posible componentes, patrón de estado, render de secciones, regeneración por sección y canal de actualización en tiempo real.
- La referencia válida no es una edición libre de contenido, sino el patrón real de syllabus: generar documento + regenerar secciones bajo instrucción textual.
- La ruta objetivo esperada es: /weeks/:weekId/learning_session.
- Conviene modelar la sesión con una estructura serializable similar a syllabus para reutilizar el flujo de UI y regeneración.
- Los datos de organización, curso y syllabus deben resolverse desde las entidades ya existentes del curso; no deben quedar embebidos de forma fija en el prompt.
- La regeneración parcial debe seguir el mismo patrón que syllabus: seleccionar una sección, enviar una instrucción textual y reemplazar solo esa sección.
- La sincronización y actualización de estado/contenido debe implementarse con Action Cable, igual que en syllabus.
- El prompt debe documentarse de forma genérica, con placeholders o referencias a contexto dinámico.

## PROMPT GENÉRICO PARA GENERACIÓN DE SESIÓN DE APRENDIZAJE

Genera una sesión de aprendizaje siguiendo exactamente la estructura institucional definida para este tipo de documento.

Usa como contexto:
- los datos de la organización asociados al curso,
- los datos del curso,
- la información del syllabus ya existente,
- el nombre de la sesión,
- el indicador de logro de la sesión,
- la carga horaria correspondiente,
- y el tipo de instrumento de evaluación definido o inferido desde el syllabus.

La salida debe respetar obligatoriamente esta estructura:

**Parte I. Información general**
Incluir únicamente:
- Sesión de Aprendizaje
- Indicador de logro de la sesión

**Parte II. Secuencia didáctica**
Debe contener los momentos:
- Inicio
- Proceso
- Cierre

Cada momento debe incluir:
- Estrategia
- Actividades enumeradas
- Recursos
- Tiempo expresado en minutos

La distribución del tiempo debe calcularse según la carga horaria real definida para la sesión, tomando como base la duración obtenida del syllabus.

**Parte III. Actividad de evaluación**
Debe incluir una tabla con:
- indicador de logro,
- técnica,
- instrumento,
- peso,
- momento.

Además, debe incluir el instrumento de evaluación correspondiente, según aplique:
- rúbrica, o
- lista de cotejo.

**Reglas de salida:**
- Mantener tono académico, claro, formal y coherente.
- No incluir campos adicionales fuera de la estructura esperada.
- No inventar datos que deban provenir del curso o del syllabus.
- Expresar los tiempos en minutos.
- Asegurar consistencia entre sesión, indicador de logro, secuencia didáctica y evaluación.
- Priorizar una estructura serializable y estable para renderizado y regeneración por secciones.

La generación debe ser compatible con:
- renderizado por secciones,
- regeneración parcial por sección a partir de instrucciones de texto,
- y actualización en tiempo real del documento.
