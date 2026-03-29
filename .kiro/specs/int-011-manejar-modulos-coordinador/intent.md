**INTENT ID:** INT-011
**CATEGORÍA:** NUEVA FUNCIONALIDAD
**NOMBRE DEL INTENT:** Manejar módulos dentro de un plan de estudios como coordinador

## NECESIDAD / PROBLEMA
Actualmente, desde la vista de coordinador de un plan de estudios no se pueden gestionar los módulos académicos con la misma capacidad que existe en administración. Se requiere que el coordinador pueda visualizar, crear, editar y eliminar módulos académicos dentro de su contexto de trabajo.

## OBJETIVO DEL INTENT
Habilitar en el flujo de coordinador la gestión completa de módulos académicos dentro de un plan de estudios (CRUD), replicando el comportamiento funcional existente en administración.

## ALCANCE
Agregar en el show de coordinador la capacidad de:
- ver módulos académicos del plan de estudios
- crear módulos académicos
- editar módulos académicos existentes
- eliminar módulos académicos
- reutilizar como referencia funcional el manejo actual disponible en administración

Contexto origen:
http://localhost:3000/coordinator/curriculum_plans/4

Referencia funcional existente:
- admin/curriculum_management/curriculum_plans/136
- admin/curriculum_management/curriculum_plans/136/modular_certifications/74/edit

## NO INCLUYE
- No incluye rediseño funcional del módulo de administración.
- No incluye cambios de permisos fuera del rol coordinador.
- No incluye definición de nuevas reglas de negocio para módulos académicos.

## CRITERIOS DE ACEPTACIÓN
- El coordinador puede visualizar los módulos académicos asociados al plan de estudios.
- El coordinador puede crear un nuevo módulo académico.
- El coordinador puede editar un módulo académico existente.
- El coordinador puede eliminar un módulo académico.
- Se solicita confirmación antes de eliminar un módulo.
- La experiencia funcional en coordinador sigue el mismo patrón que la vista de administración.
- Los cambios (crear, editar, eliminar) se reflejan correctamente en el plan de estudios.

## EVIDENCIA ESPERADA
Capturas o demo del flujo en coordinador mostrando:
- listado de módulos en el show del plan de estudios
- creación de un módulo
- edición de un módulo existente
- eliminación de un módulo con confirmación

## NOTAS TÉCNICAS
Tomar como referencia la implementación existente en:
- admin/curriculum_management/curriculum_plans/:id
- admin/curriculum_management/curriculum_plans/:id/modular_certifications/:modular_certification_id/edit

Punto de entrada objetivo en coordinador:
/coordinator/curriculum_plans/:id

Considerar:
- reutilización de formularios/componentes de admin
- manejo de permisos para rol coordinador
- confirmación de eliminación (modal o similar)
- validación de dependencias antes de eliminar (si aplica)
