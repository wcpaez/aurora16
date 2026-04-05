**INTENT ID:** INT-015
**CATEGORÍA:** Cambio funcional
**NOMBRE DEL INTENT:** Generar Word con datos del sílabo

## NECESIDAD / PROBLEMA
Actualmente en app/courses/86/syllabus existe el botón Aprobar syllabus, el cual ya está conectado a un job que ejecuta el script generate_syllabus_document.py. Sin embargo, la generación actual es dummy: devuelve un Word y lo sube, pero no construye el documento con los datos reales del sílabo ni con una estructura de template parametrizable.

## OBJETIVO DEL INTENT
Implementar la generación real del documento Word del sílabo usando un template con variables dinámicas, tomando como fuente el contenido que se muestra en /app/courses/87/syllabus y estructurando correctamente las secciones e iteraciones necesarias para poblar el documento.

## ALCANCE
- Revisar cómo se construye y presenta el contenido del sílabo en /app/courses/87/syllabus.
- Identificar las secciones del sílabo que deben reflejarse en el documento Word.
- Definir las variables que serán enviadas al template.
- Definir el formato correcto de datos para variables simples, listas e iteraciones.
- Crear el template Word base para la generación del documento.
- Ajustar generate_syllabus_document.py para poblar el template con datos reales.
- Mantener la integración con el botón Aprobar syllabus y el job ya existente.

## NO INCLUYE
- Rediseño funcional de la UI de syllabus.
- Cambios en el flujo de aprobación.
- Generación de otros formatos distintos a Word.
- Cambios de contenido editorial del sílabo fuera de su representación en documento.

## CRITERIOS DE ACEPTACIÓN
- Al aprobar un syllabus, el job genera un documento Word usando datos reales del curso/sílabo.
- El template Word contiene variables correctamente definidas para todas las secciones requeridas.
- Las secciones repetibles del sílabo se generan correctamente mediante iteración.
- El contenido del documento refleja la estructura y datos visibles en la vista de syllabus.
- El archivo generado se sube correctamente como parte del flujo actual.
- La solución contempla valores faltantes o secciones vacías sin romper la generación.

## EVIDENCIA ESPERADA
- Template Word entregado y versionado.
- Definición explícita de variables y estructura de payload para el template.
- Script generate_syllabus_document.py actualizado para usar datos reales.
- Ejemplo de documento generado correctamente con datos de un syllabus.
- Validación funcional desde el botón Aprobar syllabus hasta la subida del archivo.

## NOTAS TÉCNICAS
- Revisar la estructura de datos disponible en la vista /app/courses/87/syllabus y su origen.
- Definir un contrato de datos claro entre la capa que arma el syllabus y el script generador.
- Considerar placeholders para campos simples y bloques iterables para secciones repetidas.
- Alinear naming de variables con la estructura del template para evitar acoplamiento frágil.
- Validar compatibilidad entre el motor de templating Word usado y la forma de representar listas/secciones.
