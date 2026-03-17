# Requirements Document

## Introduction

This document defines the requirements for fixing two critical security warnings detected by Brakeman in the Aurora16 application. The first warning relates to Mass Assignment vulnerability in the admin users controller, where sensitive attributes can be modified through user input. The second warning concerns Command Injection vulnerability in the syllabus document generation job, where shell command execution uses string interpolation with file paths.

## Glossary

- **Aurora16**: The Rails application for curriculum management and academic planning
- **Brakeman**: Static analysis security scanner for Ruby on Rails applications
- **Mass Assignment**: Security vulnerability where user input can modify unintended model attributes
- **Command Injection**: Security vulnerability where user-controlled data is used in shell command execution
- **Admin Users Controller**: Controller responsible for managing user accounts in the admin namespace
- **Generate Syllabus Document Job**: Background job that generates Word documents from syllabus data using Python script
- **Strong Parameters**: Rails security feature that requires explicit whitelisting of permitted attributes
- **Open3**: Ruby standard library module for executing external commands with control over stdin, stdout, and stderr

## Requirements

### Requirement INT-003-1

**User Story:** Como administrador del sistema, quiero que los atributos sensibles de usuarios estén protegidos contra modificación no autorizada, para prevenir escalación de privilegios.

#### Acceptance Criteria

1. THE Admin Users Controller SHALL separate sensitive attributes from regular user attributes in parameter handling
2. THE Admin Users Controller SHALL require explicit authorization checks before allowing modification of admin status
3. THE Admin Users Controller SHALL require explicit authorization checks before allowing modification of active_courses_limit
4. THE Admin Users Controller SHALL require explicit authorization checks before allowing modification of access_expires_at
5. WHEN Brakeman analyzes the Admin Users Controller, THE Aurora16 SHALL produce zero Mass Assignment warnings

### Requirement INT-003-2

**User Story:** Como desarrollador del sistema, quiero que la ejecución de comandos externos sea segura contra inyección, para prevenir ejecución arbitraria de código.

#### Acceptance Criteria

1. THE Generate Syllabus Document Job SHALL use array-based argument passing for external command execution
2. THE Generate Syllabus Document Job SHALL avoid string interpolation in command construction
3. THE Generate Syllabus Document Job SHALL pass the Python script path as a separate argument
4. THE Generate Syllabus Document Job SHALL pass template, data, and output file paths as separate arguments
5. WHEN Brakeman analyzes the Generate Syllabus Document Job, THE Aurora16 SHALL produce zero Command Injection warnings

### Requirement INT-003-3

**User Story:** Como administrador del sistema, quiero que la funcionalidad de actualización de usuarios continúe operando correctamente después de los cambios de seguridad, para mantener las capacidades administrativas.

#### Acceptance Criteria

1. WHEN an admin updates non-sensitive user attributes, THE Admin Users Controller SHALL process the update successfully
2. WHEN an admin updates sensitive user attributes through the authorized mechanism, THE Admin Users Controller SHALL process the update successfully
3. THE Admin Users Controller SHALL display appropriate success messages after successful updates
4. THE Admin Users Controller SHALL display appropriate error messages when updates fail validation

### Requirement INT-003-4

**User Story:** Como docente del sistema, quiero que la generación de documentos de sílabo continúe funcionando correctamente después de los cambios de seguridad, para poder descargar mis sílabos.

#### Acceptance Criteria

1. WHEN a syllabus document generation is triggered, THE Generate Syllabus Document Job SHALL execute the Python script successfully
2. WHEN the Python script completes successfully, THE Generate Syllabus Document Job SHALL attach the generated document to the syllabus
3. WHEN the Python script fails, THE Generate Syllabus Document Job SHALL log appropriate error messages
4. THE Generate Syllabus Document Job SHALL broadcast appropriate notifications to the user interface

### Requirement INT-003-5

**User Story:** Como equipo de desarrollo, queremos validar que todas las correcciones de seguridad sean efectivas, para garantizar que los riesgos identificados estén mitigados.

#### Acceptance Criteria

1. WHEN Brakeman performs a security scan after the fixes, THE Aurora16 SHALL report zero warnings for Mass Assignment in Admin Users Controller
2. WHEN Brakeman performs a security scan after the fixes, THE Aurora16 SHALL report zero warnings for Command Injection in Generate Syllabus Document Job
3. THE Aurora16 SHALL maintain all existing functional tests passing after security fixes
4. THE Aurora16 SHALL provide evidence of before and after Brakeman scan results
