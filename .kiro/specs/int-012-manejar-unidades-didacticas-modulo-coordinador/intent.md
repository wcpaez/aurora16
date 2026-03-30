**INTENT ID:** INT-012
**CATEGORÍA:** Nueva funcionalidad
**NOMBRE DEL INTENT:** Manejar unidades didácticas en un módulo certificable como coordinador

## NECESIDAD / PROBLEMA
Actualmente la gestión de unidades didácticas dentro de módulos formativos está disponible en la zona de admin, pero no en la vista de coordinador bajo /curriculum_plans/:id. Esto impide que el coordinador pueda mantener la misma operativa de creación, edición y agregado de unidades didácticas dentro de módulos certificables.

## OBJETIVO DEL INTENT
Habilitar para el rol coordinador la gestión de unidades didácticas dentro de los módulos formativos de un curriculum plan, replicando el flujo funcional ya existente en la zona de admin.

## ALCANCE
Permitir que, dentro de /curriculum_plans/4 y en general /curriculum_plans/:id, el coordinador pueda:
- visualizar módulos formativos
- crear unidades didácticas dentro de un módulo formativo
- agregar unidades didácticas existentes o nuevas según el flujo actual de admin
- editar unidades didácticas asociadas al módulo
- mantener una experiencia similar a la existente en admin/curriculum_management

## NO INCLUYE
- rediseño del flujo de admin
- cambios en la lógica de negocio de módulos formativos
- cambios de permisos para otros roles
- refactor mayor de curriculum plans fuera del caso de coordinador

## CRITERIOS DE ACEPTACIÓN
- Desde la vista de coordinador en /curriculum_plans/:id se pueden gestionar unidades didácticas dentro de módulos formativos.
- El coordinador puede crear una nueva unidad didáctica asociada a un módulo formativo.
- El coordinador puede editar una unidad didáctica ya asociada.
- El comportamiento funcional sigue el mismo patrón que hoy existe en admin.
- La navegación y acciones están disponibles desde la sección donde el coordinador gestiona módulos formativos.
- Los cambios persisten correctamente y se reflejan al volver a cargar la página.
- El acceso respeta permisos de coordinador.

## EVIDENCIA ESPERADA
- Capturas o video del flujo en /curriculum_plans/:id mostrando creación y edición de unidades didácticas dentro de un módulo.
- PR o commit con la implementación.
- Validación funcional comparando el flujo de coordinador con el flujo existente en admin.

## NOTAS TÉCNICAS
Tomar como referencia el flujo existente en:
- admin/curriculum_management/modular_certifications/74/didactic_units/new
- admin/curriculum_management/curriculum_plans/136

Replicar en coordinador la secuencia actual de "crear/agregar módulo" y luego "crear/agregar unidad didáctica".

Revisar reutilización de componentes, formularios, rutas y políticas/autorización ya implementadas en admin.

Confirmar si la gestión será sobre los mismos endpoints o si requiere rutas específicas para coordinador.
