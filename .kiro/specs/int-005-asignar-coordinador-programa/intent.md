**INTENT ID:** INT-005
**CATEGORÍA:** Cambio funcional
**NOMBRE DEL INTENT:** Asignar coordinador a un programa académico

## NECESIDAD / PROBLEMA
Actualmente un administrador puede gestionar organizaciones y programas académicos, pero no puede asignar un coordinador académico a un programa. Esto impide completar la configuración operativa del programa dentro de una funcionalidad ya existente.

## OBJETIVO DEL INTENT
Habilitar que un administrador asigne un coordinador académico a un programa académico, validando que un coordinador solo pueda estar asignado a un programa a la vez.

## ALCANCE
- Permitir desde la gestión de programas académicos seleccionar y asignar un coordinador académico a un programa.
- Validar la restricción de unicidad de asignación por coordinador.
- Mostrar la asignación registrada en el programa.

## NO INCLUYE
- Gestión administrativa de organizaciones.
- Gestión base de programas académicos.
- Creación de usuarios.
- Flujos adicionales de aprobación.
- Asignación de múltiples coordinadores a un mismo programa.

## CRITERIOS DE ACEPTACIÓN
- El administrador puede asignar un coordinador académico a un programa académico.
- El sistema valida que un coordinador no pueda ser asignado a más de un programa al mismo tiempo.
- Si el coordinador ya está asignado a otro programa, el sistema bloquea la acción e informa el motivo.
- La asignación queda persistida y visible en el detalle del programa.
- La funcionalidad opera sobre la gestión existente de programas académicos sin alterar las capacidades ya implementadas.

## EVIDENCIA ESPERADA
Capturas o demo del flujo de asignación de coordinador a programa, validación del mensaje de error cuando el coordinador ya pertenece a otro programa, y visualización de la asignación guardada en el programa.

## NOTAS TÉCNICAS
Requiere validar la relación entre coordinador y programa con restricción de unicidad por coordinador. Revisar si la asignación será obligatoria u opcional para el programa. Confirmar si debe existir opción de reemplazar o desasignar coordinador.
