**INTENT ID:** INT-014
**CATEGORÍA:** Cambio funcional
**NOMBRE DEL INTENT:** Mejorar dashboard de coordinador

## NECESIDAD / PROBLEMA
El dashboard de coordinador actualmente muestra placeholders y secciones sin uso real, como "sección de desarrollo" y mensajes de "próximamente", lo que genera ruido visual y reduce la utilidad de la vista.

Además, la sección superior de descripción del programa no presenta información relevante y resumida sobre Competencias Específicas (Unidades de Competencia), Competencias para la Empleabilidad y Ámbitos de Desempeño.

## OBJETIVO DEL INTENT
Mejorar la experiencia y utilidad del dashboard de coordinador eliminando elementos vacíos o no utilizados, y enriqueciendo la cabecera con información clave del programa, mostrando cantidades totales y permitiendo consultar el detalle de cada grupo de información.

## ALCANCE
- Retirar del dashboard los placeholders no utilizados.
- Eliminar la sección de desarrollo que no aporta valor actual.
- Eliminar textos o bloques con la etiqueta "próximamente".
- Completar la zona superior de descripción del programa con datos relevantes.
- Mostrar la cantidad total de:
  - Competencias Específicas (Unidades de Competencia)
  - Competencias para la Empleabilidad
  - Ámbitos de Desempeño
- Permitir visualizar el detalle de cada grupo al hacer click, por ejemplo mediante collapse, acordeón o componente similar.
- Mostrar el desglose de cada grupo usando información real disponible en el sistema.

## NO INCLUYE
- Rediseño completo del dashboard.
- Creación de nuevas entidades académicas o cambios en el modelo de datos, salvo ajustes menores necesarios para exponer la información.
- Cambios en permisos o roles del coordinador.
- Nuevas secciones adicionales fuera de las mencionadas.

## CRITERIOS DE ACEPTACIÓN
- El dashboard ya no muestra placeholders ni bloques "próximamente" innecesarios.
- La sección "desarrollo" deja de visualizarse si no tiene uso definido.
- La cabecera o zona superior muestra información relevante del programa.
- Se visualiza el total de Competencias Específicas (Unidades de Competencia).
- Se visualiza el total de Competencias para la Empleabilidad.
- Se visualiza el total de Ámbitos de Desempeño.
- Cada bloque permite expandir o contraer su detalle al hacer click.
- El detalle mostrado corresponde a datos reales y consistentes con la información registrada del programa.
- La mejora mantiene una visualización clara y ordenada en desktop.

## EVIDENCIA ESPERADA
- Capturas del antes y después del dashboard.
- Evidencia visual de la cabecera con totales mostrados.
- Evidencia del comportamiento expandible/colapsable en cada bloque.
- Validación funcional con un programa que tenga datos cargados en las tres categorías.

## NOTAS TÉCNICAS
- Evaluar uso de componente collapse/acordeón reutilizable para mantener consistencia visual.
- Confirmar origen de datos para Competencias Específicas, Competencias para la Empleabilidad y Ámbitos de Desempeño.
- Validar comportamiento cuando alguna categoría no tenga registros: mostrar total en 0 y estado vacío claro.
- Revisar textos y labels visibles para corregir redacción y consistencia.
