# Documento de Requerimientos

## Introducción

Este documento define los requerimientos para corregir dos advertencias críticas de seguridad detectadas por Brakeman en la aplicación Aurora16. La primera advertencia se relaciona con vulnerabilidad de Mass Assignment en el controlador de usuarios admin, donde atributos sensibles pueden ser modificados a través de entrada de usuario. La segunda advertencia concierne vulnerabilidad de Command Injection en el job de generación de documentos de sílabo, donde la ejecución de comandos shell usa interpolación de strings con rutas de archivos.

## Glosario

- **Aurora16**: La aplicación Rails para gestión curricular y planificación académica
- **Brakeman**: Escáner de análisis estático de seguridad para aplicaciones Ruby on Rails
- **Mass Assignment**: Vulnerabilidad de seguridad donde entrada de usuario puede modificar atributos no intencionados del modelo
- **Command Injection**: Vulnerabilidad de seguridad donde datos controlados por usuario se usan en ejecución de comandos shell
- **Admin Users Controller**: Controlador responsable de gestionar cuentas de usuario en el namespace admin
- **Generate Syllabus Document Job**: Job en segundo plano que genera documentos Word desde datos de sílabo usando script Python
- **Strong Parameters**: Característica de seguridad de Rails que requiere lista blanca explícita de atributos permitidos
- **Open3**: Módulo de librería estándar de Ruby para ejecutar comandos externos con control sobre stdin, stdout y stderr

## Requerimientos

### Requerimiento INT-003-1

**User Story:** Como administrador del sistema, quiero que los atributos sensibles de usuarios estén protegidos contra modificación no autorizada, para prevenir escalación de privilegios.

#### Criterios de Aceptación

1. EL Admin Users Controller DEBERÁ separar atributos sensibles de atributos regulares de usuario en el manejo de parámetros
2. EL Admin Users Controller DEBERÁ requerir verificaciones de autorización explícitas antes de permitir modificación del estado admin
3. EL Admin Users Controller DEBERÁ requerir verificaciones de autorización explícitas antes de permitir modificación de active_courses_limit
4. EL Admin Users Controller DEBERÁ requerir verificaciones de autorización explícitas antes de permitir modificación de access_expires_at
5. CUANDO Brakeman analiza el Admin Users Controller, EL Aurora16 DEBERÁ producir cero advertencias de Mass Assignment

### Requerimiento INT-003-2

**User Story:** Como desarrollador del sistema, quiero que la ejecución de comandos externos sea segura contra inyección, para prevenir ejecución arbitraria de código.

#### Criterios de Aceptación

1. EL Generate Syllabus Document Job DEBERÁ usar paso de argumentos basado en arrays para ejecución de comandos externos
2. EL Generate Syllabus Document Job DEBERÁ evitar interpolación de strings en construcción de comandos
3. EL Generate Syllabus Document Job DEBERÁ pasar la ruta del script Python como argumento separado
4. EL Generate Syllabus Document Job DEBERÁ pasar las rutas de archivos template, data y output como argumentos separados
5. CUANDO Brakeman analiza el Generate Syllabus Document Job, EL Aurora16 DEBERÁ producir cero advertencias de Command Injection

### Requerimiento INT-003-3

**User Story:** Como administrador del sistema, quiero que la funcionalidad de actualización de usuarios continúe operando correctamente después de los cambios de seguridad, para mantener las capacidades administrativas.

#### Criterios de Aceptación

1. CUANDO un admin actualiza atributos no sensibles de usuario, EL Admin Users Controller DEBERÁ procesar la actualización exitosamente
2. CUANDO un admin actualiza atributos sensibles de usuario a través del mecanismo autorizado, EL Admin Users Controller DEBERÁ procesar la actualización exitosamente
3. EL Admin Users Controller DEBERÁ mostrar mensajes de éxito apropiados después de actualizaciones exitosas
4. EL Admin Users Controller DEBERÁ mostrar mensajes de error apropiados cuando las actualizaciones fallen validación

### Requerimiento INT-003-4

**User Story:** Como docente del sistema, quiero que la generación de documentos de sílabo continúe funcionando correctamente después de los cambios de seguridad, para poder descargar mis sílabos.

#### Criterios de Aceptación

1. CUANDO se dispara una generación de documento de sílabo, EL Generate Syllabus Document Job DEBERÁ ejecutar el script Python exitosamente
2. CUANDO el script Python se completa exitosamente, EL Generate Syllabus Document Job DEBERÁ adjuntar el documento generado al sílabo
3. CUANDO el script Python falla, EL Generate Syllabus Document Job DEBERÁ registrar mensajes de error apropiados
4. EL Generate Syllabus Document Job DEBERÁ transmitir notificaciones apropiadas a la interfaz de usuario

### Requerimiento INT-003-5

**User Story:** Como equipo de desarrollo, queremos validar que todas las correcciones de seguridad sean efectivas, para garantizar que los riesgos identificados estén mitigados.

#### Criterios de Aceptación

1. CUANDO Brakeman realiza un escaneo de seguridad después de las correcciones, EL Aurora16 DEBERÁ reportar cero advertencias de Mass Assignment en Admin Users Controller
2. CUANDO Brakeman realiza un escaneo de seguridad después de las correcciones, EL Aurora16 DEBERÁ reportar cero advertencias de Command Injection en Generate Syllabus Document Job
3. EL Aurora16 DEBERÁ mantener todas las pruebas funcionales existentes pasando después de las correcciones de seguridad
4. EL Aurora16 DEBERÁ proveer evidencia de resultados de escaneo Brakeman antes y después
