**INTENT ID:** INT-009
**CATEGORÍA:** NUEVA FUNCIONALIDAD
**NOMBRE DEL INTENT:** Gestionar plan curricular como coordinador

## NECESIDAD / PROBLEMA
Actualmente el coordinador en /coordinator no puede visualizar ni gestionar los curriculum_plans asociados a un programa académico desde su propio namespace. Esto obliga a depender de la vista administrativa o impide realizar la gestión esperada desde el rol coordinador.

## OBJETIVO DEL INTENT
Habilitar en el namespace de coordinator la visualización, creación y edición de curriculum_plans de un programa académico, reutilizando como referencia funcional la base existente en admin/curriculum_management/academic_programs/5.

## ALCANCE
- En /coordinator, debajo de la descripción del programa, listar los curriculum_plans del programa.
- Mostrar en el listado los mismos datos visibles en admin para cada curriculum_plan.
- Incluir acción para crear nuevos curriculum_plans.
- Incluir link para ver detalle de cada curriculum_plan.
- Incluir link para editar cada curriculum_plan.
- Si no existen curriculum_plans, mostrar un placeholder con llamada a la acción para crear el primero.
- Todo debe existir dentro del namespace de coordinator.

## NO INCLUYE
- Cambios en la lógica de admin.
- Rediseño del modelo de datos de curriculum_plans.
- Nuevos campos distintos a los ya manejados en admin.
- Gestión de entidades fuera de curriculum_plans.

## CRITERIOS DE ACEPTACIÓN
- Dado un programa con curriculum_plans, el coordinador ve el listado debajo de la descripción del programa en /coordinator.
- El listado muestra los mismos datos que se presentan en admin para curriculum_plans.
- Cada elemento del listado incluye un link para ver y un link para editar.
- Existe un botón o acción visible para crear un nuevo Plan de Estudio.
- Dado un programa sin curriculum_plans, se muestra un placeholder con acción para crear el primer Plan de Estudio.
- La navegación y acciones ocurren dentro del namespace de coordinator.

## EVIDENCIA ESPERADA
- Captura o video mostrando el listado de curriculum_plans en /coordinator.
- Captura o video del placeholder cuando no existen registros.
- Captura o video del flujo de creación de un nuevo curriculum_plan.
- Captura o video del acceso a ver y editar desde el listado.

## NOTAS TÉCNICAS
- Tomar como base funcional y visual la implementación existente en admin/curriculum_management/academic_programs/5.
- Reutilizar, en lo posible, la lógica de presentación y acciones ya existentes para curriculum_plans.
- Validar que el scope y routing correspondan al namespace de coordinator.
- Confirmar permisos de acceso del rol coordinador sobre lectura, creación y edición de curriculum_plans.
