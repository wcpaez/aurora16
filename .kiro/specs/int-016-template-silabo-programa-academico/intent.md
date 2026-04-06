**INTENT ID:** INT-016
**CATEGORÍA:** Cambio funcional
**NOMBRE DEL INTENT:** Agregar template de sílabo por programa académico para coordinador

## NECESIDAD / PROBLEMA
Actualmente solo existe la posibilidad de subir un template de sílabo a nivel organization. Esto limita la personalización cuando un programa académico necesita usar su propio formato de sílabo para los cursos que le pertenecen.

## OBJETIVO DEL INTENT
Permitir que un coordinador pueda subir y administrar un template de sílabo para su programa académico, de modo que al generar el Word del sílabo se use primero el template del programa académico del curso y, si no existe, se use el template configurado a nivel organization.

## ALCANCE
- Habilitar la carga de template de sílabo para el rol coordinador en el contexto de su programa académico.
- Asociar el template al programa académico correspondiente.
- Aplicar regla de prioridad al generar el Word del sílabo:
  - Template del programa académico del curso.
  - Template de organization.
- Mantener la generación actual como fallback cuando no exista template a nivel programa académico.

## NO INCLUYE
- Versionado de templates.
- Aprobaciones o flujos de validación del template.
- Soporte para múltiples templates por programa académico.
- Cambios al contenido académico del sílabo más allá del formato de generación.

## CRITERIOS DE ACEPTACIÓN
- Un coordinador puede subir un template de sílabo para su programa académico.
- El template queda guardado y asociado correctamente al programa académico.
- Al generar el Word de un curso con programa académico que tiene template propio, se usa ese template.
- Al generar el Word de un curso cuyo programa académico no tiene template propio, se usa el template de organization.
- La prioridad entre template de programa académico y template organization se cumple de forma consistente.
- Solo usuarios con permisos válidos pueden gestionar el template del programa académico.

## EVIDENCIA ESPERADA
- Capturas o demo de carga de template por coordinador.
- Prueba de generación de Word usando template de programa académico.
- Prueba de generación de Word usando fallback de organization.
- Evidencia de control de permisos para coordinador.

## NOTAS TÉCNICAS
- Se requiere definir dónde se almacenará la referencia del template por programa académico.
- Se debe incorporar lógica de resolución de template con precedencia por programa académico antes de consultar organization.
- Validar compatibilidad del template con el proceso actual de generación de Word.
- Revisar permisos del rol coordinador sobre configuración del programa académico.
