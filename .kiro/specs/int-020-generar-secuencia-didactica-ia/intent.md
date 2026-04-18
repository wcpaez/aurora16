**INTENT ID:** INT-020
**CATEGORÍA:** NUEVA FUNCIONALIDAD
**NOMBRE DEL INTENT:** Generar secuencia didáctica en una sesión de aprendizaje con IA

## NECESIDAD / PROBLEMA

Se necesita generar la sección II. SECUENCIA DIDÁCTICA de una sesión de aprendizaje usando principalmente la información del sílabo, manteniendo el mismo patrón ya usado en sílabo para contenido generado con IA. Esta story debe apoyarse en el prompt y flujo existente de sílabo, especialmente en la forma en que una sección puede regenerarse a partir de un comentario del usuario.

## OBJETIVO DEL INTENT

Extender el patrón actual de generación con IA usado en sílabo para permitir la generación de la sección II. SECUENCIA DIDÁCTICA en una sesión de aprendizaje, con salida simple en tabla y con soporte de regeneración por comentario siguiendo la misma lógica ya existente.

## ALCANCE

- Generar con IA la sección II. SECUENCIA DIDÁCTICA.
- Usar principalmente la información del sílabo como contexto.
- Devolver la sección en una tabla simple.
- Incluir obligatoriamente los momentos:
  - INICIO
  - PROCESO
  - CIERRE
- Cada momento debe incluir:
  - estrategias de enseñanza–aprendizaje
  - recursos / herramientas
  - tiempo
- Tomar como referencia el prompt y comportamiento ya existente en sílabo para generación de contenido con IA.
- Replicar el mismo patrón de regeneración por sección mediante comentario del usuario.
- Dejar esta sección alineada para que futuras secciones IA sigan el mismo patrón.

## NO INCLUYE

- Rediseñar el flujo general de regeneración.
- Definir un mecanismo nuevo distinto al de sílabo.
- Generar en este alcance las secciones III. ACTIVIDADES DE EVALUACIÓN y IV. LISTA DE COTEJO / EVALUACIÓN.
- Definiciones de storage, modelos o stack técnico.

## CRITERIOS DE ACEPTACIÓN

- La generación de II. SECUENCIA DIDÁCTICA sigue el mismo patrón que sílabo para contenido generado con IA.
- La implementación toma como referencia el prompt existente de sílabo, especialmente su comportamiento de regeneración por sección.
- La IA devuelve una tabla simple y legible.
- La tabla incluye siempre Inicio, Proceso y Cierre.
- Cada fila contiene actividades, recursos/herramientas y tiempo.
- La sección puede regenerarse mediante comentario del usuario, siguiendo la misma lógica ya usada en sílabo.
- No se introduce un flujo alterno o paralelo al patrón actual.

## EVIDENCIA ESPERADA

- Prompt de generación para II. SECUENCIA DIDÁCTICA alineado al estilo del prompt de sílabo.
- Prompt de regeneración de esta sección basado en el mismo patrón de sílabo.
- Salida esperada en formato de tabla simple.
- Validación funcional de que la sección puede regenerarse con comentario sin romper el patrón existente.

## NOTAS TÉCNICAS

Esta story debe dejar explícito que el equipo debe revisar el prompt actual de sílabo y usar ese mismo enfoque como base para esta nueva sección. La intención no es inventar otra forma de regenerar contenido, sino imitar y extender el patrón existente para una nueva sección generada con IA.

**La generación de la sección II. SECUENCIA DIDÁCTICA debe seguir el mismo patrón ya implementado en sílabo para secciones generadas con IA. Para ello, se debe tomar como referencia el prompt actual de sílabo y la forma en que una sección se regenera a partir de un comentario del usuario, replicando ese comportamiento en esta nueva sección.**

### Prompt base propuesto:

```
Genera únicamente la sección II. SECUENCIA DIDÁCTICA de una sesión de aprendizaje, usando principalmente la información del sílabo.

Instrucciones:
- Devuelve solo una tabla simple.
- La tabla debe tener estas columnas:
   1. MOMENTOS
   2. ESTRATEGIAS DE ENSEÑANZA – APRENDIZAJE
   3. RECURSOS / HERRAMIENTAS
   4. TIEMPO
- Debe incluir siempre estos 3 momentos:
  - INICIO
  - PROCESO
  - CIERRE
- En cada momento redacta actividades claras, concretas y coherentes con el sílabo.
- En INICIO incluye motivación, recuperación de saberes previos y conflicto cognitivo.
- En PROCESO incluye construcción del aprendizaje, desarrollo de actividades y acompañamiento docente.
- En CIERRE incluye reflexión, metacognición y síntesis del aprendizaje.
- Usa tono pedagógico, claro y operativo.
- Basa la respuesta principalmente en el propósito de aprendizaje, competencias, capacidades, desempeños, evidencias, tema y recursos del sílabo.
- No generes actividades de evaluación ni lista de cotejo.
- No agregues texto fuera de la tabla.

Contexto del sílabo:
{{syllabus_context}}
```

### Prompt de regeneración alineado al patrón esperado:

```
Regenera únicamente la sección II. SECUENCIA DIDÁCTICA de la sesión de aprendizaje.

Debes tomar como base:
- la información del sílabo,
- la sección actual,
- el comentario del usuario.

Instrucciones:
- Devuelve solo una tabla simple.
- Mantén las columnas:
  - MOMENTOS
  - ESTRATEGIAS DE ENSEÑANZA – APRENDIZAJE
  - RECURSOS / HERRAMIENTAS
  - TIEMPO
- Mantén obligatoriamente los momentos:
  - INICIO
  - PROCESO
  - CIERRE
- Ajusta la sección según el comentario del usuario sin salir del alcance de esta sección.
- Conserva coherencia con el sílabo.
- No generes otras secciones.
- No expliques cambios ni agregues texto fuera de la tabla.

Contexto del sílabo:
{{syllabus_context}}

Sección actual:
{{current_section}}

Comentario del usuario:
{{regeneration_comment}}
```

### Salida esperada:

| MOMENTOS | ESTRATEGIAS DE ENSEÑANZA – APRENDIZAJE | RECURSOS / HERRAMIENTAS | TIEMPO |
|---|---|---|---|
| INICIO | ... | ... | ... |
| PROCESO | ... | ... | ... |
| CIERRE | ... | ... | ... |

**La frase más importante para que no se malinterprete sería esta:**

Tomar como referencia el prompt actual de sílabo e imitar el patrón existente de regeneración por sección mediante comentario del usuario, aplicándolo a la sección II. SECUENCIA DIDÁCTICA.
