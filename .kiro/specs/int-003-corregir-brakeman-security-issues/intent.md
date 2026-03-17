**INTENT ID:** INT-003
**CATEGORÍA:** CORRECCIÓN
**NOMBRE DEL INTENT:** Corregir Brakeman security issues

## NECESIDAD / PROBLEMA
El análisis de seguridad reporta 2 warnings en la aplicación:
- Mass Assignment en app/controllers/admin/users_controller.rb:34, por permitir atributos potencialmente peligrosos como :admin, :active_courses_limit y :access_expires_at.
- Command Injection en app/jobs/generate_syllabus_document_job.rb:40, por ejecutar un comando con interpolación de paths en Open3.capture3(...).

## OBJETIVO DEL INTENT
Eliminar los warnings de seguridad detectados por Brakeman, reduciendo el riesgo de escalación de privilegios y ejecución insegura de comandos en la aplicación.

## ALCANCE
- Ajustar el manejo de parámetros permitidos en admin/users_controller.rb.
- Revisar y corregir la invocación de Open3.capture3 en generate_syllabus_document_job.rb.
- Validar que Brakeman no reporte estos 2 hallazgos después del cambio.

## NO INCLUYE
- Refactor general de controllers o jobs no relacionados.
- Cambios funcionales en la gestión de usuarios fuera del problema detectado.
- Endurecimiento integral de seguridad más allá de los warnings reportados.

## CRITERIOS DE ACEPTACIÓN
- El warning de Mass Assignment deja de aparecer en admin/users_controller.rb.
- El warning de Command Injection deja de aparecer en generate_syllabus_document_job.rb.
- La funcionalidad administrativa de actualización de usuarios sigue operando correctamente con los campos autorizados.
- La generación de syllabus sigue funcionando correctamente tras el cambio técnico.
- La ejecución de Brakeman posterior al ajuste reporta 0 hallazgos para estos checks.

## EVIDENCIA ESPERADA
- Resultado de Brakeman antes y después del cambio.
- Diff o PR con la corrección en los archivos afectados.
- Evidencia de prueba funcional para actualización de usuarios y generación de syllabus.

## NOTAS TÉCNICAS
- Warning 1: PermitAttributes sobre params.require(:user).permit(...).
  - Revisar si atributos sensibles como :admin deben salir de strong params o gestionarse con una ruta/control específico.
- Warning 2: Execute por uso de Open3.capture3 con comando construido como string.
  - Evaluar uso de argumentos separados en Open3.capture3 para evitar interpretación insegura por shell.
- Archivos impactados:
  - app/controllers/admin/users_controller.rb
  - app/jobs/generate_syllabus_document_job.rb
