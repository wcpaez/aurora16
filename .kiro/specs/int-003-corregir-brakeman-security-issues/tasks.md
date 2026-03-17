# Plan de Implementación

- [ ] INT-003-BOLT-001: Ejecutar escaneo de seguridad Brakeman baseline
  - Ejecutar escaneo Brakeman para capturar advertencias actuales
  - Documentar las dos advertencias específicas (Mass Assignment y Command Injection)
  - Guardar salida del escaneo para comparación después de las correcciones
  - _Requerimientos: INT-003-5_

- [ ] INT-003-BOLT-002: Corregir vulnerabilidad de Mass Assignment en Admin Users Controller
  - Modificar método `user_params` para separar atributos regulares y sensibles
  - Agregar lógica condicional para permitir atributos sensibles solo para usuarios admin
  - Usar verificación `current_user.admin?` para autorización
  - Agregar comentario de código explicando la justificación de seguridad
  - _Requerimientos: INT-003-1, INT-003-3_

- [x] INT-003-BOLT-003: Corregir vulnerabilidad de Command Injection en Generate Syllabus Document Job
  - Reemplazar construcción de comando con interpolación de strings por argumentos basados en array
  - Pasar "python3" como el comando
  - Pasar python_script.to_s como primer argumento
  - Pasar template_file.path, data_file.path, output_file.path como argumentos separados
  - Agregar comentario de código explicando la justificación de seguridad
  - _Requerimientos: INT-003-2, INT-003-4_

- [ ] INT-003-BOLT-004: Verificar que las advertencias de Brakeman están resueltas
  - Ejecutar escaneo Brakeman después de implementar las correcciones
  - Verificar cero advertencias de Mass Assignment para Admin Users Controller
  - Verificar cero advertencias de Command Injection para Generate Syllabus Document Job
  - Comparar resultados de escaneo antes y después
  - _Requerimientos: INT-003-5_

- [ ]* INT-003-BOLT-005: Agregar pruebas de controlador para lógica de autorización
  - Crear prueba para usuario no-admin actualizando atributos regulares
  - Crear prueba para usuario no-admin intentando actualizar atributos sensibles
  - Crear prueba para usuario admin actualizando todos los atributos incluyendo sensibles
  - Verificar que atributos sensibles son filtrados para usuarios no-admin
  - _Requerimientos: INT-003-3_

- [ ]* INT-003-BOLT-006: Agregar pruebas de job para ejecución segura de comandos
  - Crear prueba verificando que Open3.capture3 es llamado con argumentos array
  - Crear prueba verificando que no hay interpolación de strings en comando
  - Mockear Open3.capture3 para verificar estructura de argumentos
  - Verificar que generación exitosa de documento sigue funcionando
  - _Requerimientos: INT-003-4_

- [ ]* INT-003-BOLT-007: Realizar pruebas funcionales manuales
  - Probar usuario admin actualizando perfil de otro usuario con todos los campos
  - Probar usuario admin modificando campos sensibles (estado admin, límites de cursos, expiración)
  - Probar docente disparando generación de documento de sílabo
  - Verificar que documento generado se descarga correctamente
  - Documentar resultados de pruebas
  - _Requerimientos: INT-003-3, INT-003-4_
