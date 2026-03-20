**INTENT ID:** INT-006
**CATEGORÍA:** NUEVA FUNCIONALIDAD
**NOMBRE DEL INTENT:** Acceso a programas académicos para coordinador

## NECESIDAD / PROBLEMA
Actualmente, en el namespace coordinador no se visualiza de forma clara el programa académico asociado al usuario con rol de coordinador. Esto dificulta identificar rápidamente el contexto funcional del coordinador y manejar adecuadamente los casos donde no tenga un programa académico asignado.

## OBJETIVO DEL INTENT
Mostrar en el namespace coordinador el programa académico del cual es responsable el usuario coordinador. Si no tiene un programa académico asignado, se debe mostrar un placeholder.

## ALCANCE
- Validar si el usuario autenticado en el namespace coordinador tiene un programa académico asociado.
- Mostrar el nombre del programa académico asignado al coordinador.
- Mostrar un placeholder cuando el coordinador no tenga programa académico asociado.
- Aplicar este comportamiento dentro de la vista o contexto correspondiente del namespace coordinador.

## NO INCLUYE
- Creación o edición de programas académicos.
- Asignación manual de programas académicos a coordinadores.
- Cambios en otros namespaces o roles distintos a coordinador.
- Reglas nuevas de negocio para asociación coordinador-programa académico.

## CRITERIOS DE ACEPTACIÓN
- Dado un usuario con rol coordinador y con programa académico asignado, cuando ingresa al namespace coordinador, entonces se muestra el nombre de su programa académico.
- Dado un usuario con rol coordinador y sin programa académico asignado, cuando ingresa al namespace coordinador, entonces se muestra un placeholder.
- La vista no debe fallar ni mostrar error si el coordinador no tiene programa académico asociado.
- La información mostrada debe corresponder al programa académico realmente vinculado al coordinador autenticado.

## EVIDENCIA ESPERADA
- Captura de pantalla del namespace coordinador mostrando un programa académico asignado.
- Captura de pantalla del namespace coordinador mostrando el placeholder cuando no existe programa asociado.
- Evidencia de prueba funcional para ambos escenarios.

## NOTAS TÉCNICAS
- Validar la fuente de datos desde donde se obtiene la relación entre coordinador y programa académico.
- Definir el texto exacto del placeholder.
- Confirmar en qué componente o sección del namespace coordinador debe mostrarse esta información.
- Considerar manejo seguro de valores nulos o ausencia de asociación.
