# Requirements Document

## Introduction

Este documento define los requerimientos para habilitar una sección exclusiva para el rol de Coordinador en la aplicación Aurora16. Actualmente, el sistema cuenta con usuarios admin (con privilegios administrativos completos) y usuarios regulares que funcionan como profesores gestionando cursos y syllabus. El objetivo es implementar un sistema de roles para usuarios regulares (coordinador o profesor) donde el rol coordinador tendrá acceso a una nueva zona exclusiva, manteniendo la consistencia visual con las secciones existentes de cursos y syllabus, y preparando la base estructural para futuras funcionalidades específicas de coordinación. Es importante destacar que el sistema de roles aplica únicamente a usuarios regulares (no-admin), ya que los admins operan de forma independiente con acceso completo al sistema. Este alcance NO incluye la implementación de funcionalidades operativas del Coordinador, solo la estructura base de navegación, visualización y control de acceso por rol.

## Glossary

- **Coordinador**: Nuevo rol de usuario regular en Aurora16 que tendrá acceso a una sección exclusiva para gestionar tareas de coordinación académica
- **Profesor**: Rol de usuario regular en Aurora16 que gestiona cursos y syllabus (rol actual por defecto)
- **Admin**: Usuario con privilegios administrativos completos, independiente del sistema de roles regular
- **Regular User**: Usuario no-admin que tiene asignado un rol específico (coordinador o profesor)
- **Aurora16**: La aplicación Rails de gestión curricular y planificación académica
- **User**: Modelo de usuario del sistema que gestiona roles y permisos
- **Role**: Atributo que define el tipo de funcionalidad accesible para usuarios regulares (coordinador o profesor), no aplica a admins
- **Coordinator Section**: Nueva sección exclusiva del sistema accesible solo para usuarios regulares con rol Coordinador
- **App Namespace**: Espacio de nombres de Rails para funcionalidades de usuarios autenticados no-admin
- **Navigation**: Sistema de menús y enlaces que permite a los usuarios moverse entre secciones de la aplicación
- **Access Control**: Mecanismo de seguridad que restringe el acceso a recursos basándose en roles de usuario
- **Layout**: Estructura visual y de navegación compartida entre vistas de una sección

## Requirements

### Requirement INT-004-1

**User Story:** Como administrador del sistema, quiero que el modelo User soporte un sistema de roles para usuarios regulares (coordinador o profesor), para poder asignar roles específicos a usuarios no-admin que gestionarán diferentes tipos de tareas.

#### Acceptance Criteria

1. THE User Model SHALL include a role attribute that identifies the role type for regular users with values coordinator or profesor
2. THE User Model SHALL provide a method to check if a regular user has the coordinator role
3. THE User Model SHALL provide a method to check if a regular user has the profesor role
4. THE User Model SHALL provide a scope to query all regular users with the coordinator role
5. THE User Model SHALL provide a scope to query all regular users with the profesor role
6. THE User Model SHALL NOT apply the role attribute to admin users as admins operate independently of the role system

### Requirement INT-004-2

**User Story:** Como usuario regular con rol Coordinador, quiero acceder a una sección exclusiva desde el menú de navegación, para poder gestionar mis tareas de coordinación sin interferir con otras secciones del sistema.

#### Acceptance Criteria

1. THE Aurora16 SHALL provide a dedicated namespace for coordinator functionality within the application routes
2. THE Aurora16 SHALL provide a coordinator dashboard controller that serves as the entry point for the coordinator section
3. THE Aurora16 SHALL provide a coordinator base controller that enforces authentication and coordinator role authorization for regular users
4. WHEN a Regular User with coordinator role accesses the coordinator root path, THE Aurora16 SHALL display the coordinator dashboard
5. THE Aurora16 SHALL provide a coordinator layout that maintains visual consistency with the app namespace layout

### Requirement INT-004-3

**User Story:** Como usuario regular con rol Coordinador, quiero ver un enlace a mi sección exclusiva en el menú de navegación principal, para poder acceder rápidamente a mis funcionalidades de coordinación.

#### Acceptance Criteria

1. WHEN a Regular User with coordinator role views the navigation menu, THE Aurora16 SHALL display a link to the coordinator section
2. WHEN a Regular User with profesor role views the navigation menu, THE Aurora16 SHALL NOT display the coordinator section link
3. WHEN an Admin User views the navigation menu, THE Aurora16 SHALL NOT display the coordinator section link as admins use a separate admin interface
4. THE Aurora16 SHALL highlight the coordinator navigation link when the user is within the coordinator section
5. THE Aurora16 SHALL position the coordinator navigation link consistently with other main navigation items
6. THE Aurora16 SHALL use the same visual style for the coordinator link as other navigation items

### Requirement INT-004-4

**User Story:** Como usuario sin rol Coordinador, quiero que el sistema me impida acceder a la sección de coordinador, para mantener la seguridad y separación de responsabilidades en el sistema.

#### Acceptance Criteria

1. WHEN a Regular User with profesor role attempts to access any coordinator route, THE Aurora16 SHALL redirect the user to the app dashboard
2. WHEN an Admin User attempts to access any coordinator route, THE Aurora16 SHALL redirect the user to the admin dashboard
3. WHEN a User without coordinator role attempts to access any coordinator route, THE Aurora16 SHALL display an authorization error message
4. THE Aurora16 SHALL enforce coordinator role authorization at the controller level for all coordinator routes
5. THE Aurora16 SHALL NOT display coordinator-specific UI elements to users without coordinator role
6. THE Aurora16 SHALL log unauthorized access attempts to coordinator routes for security monitoring

### Requirement INT-004-5

**User Story:** Como usuario regular con rol Coordinador, quiero ver un dashboard inicial con estructura base, para tener un punto de partida visual consistente con otras secciones del sistema mientras se desarrollan funcionalidades específicas.

#### Acceptance Criteria

1. THE Coordinator Dashboard SHALL display a welcome message identifying the coordinator section
2. THE Coordinator Dashboard SHALL use the same card-based layout pattern as the app dashboard
3. THE Coordinator Dashboard SHALL use design system components consistent with existing sections
4. THE Coordinator Dashboard SHALL display placeholder content indicating future functionality areas
5. THE Coordinator Dashboard SHALL be responsive and accessible following Aurora16 design standards

### Requirement INT-004-6

**User Story:** Como administrador del sistema, quiero poder asignar y cambiar el rol de usuarios regulares (coordinador o profesor) desde la interfaz de administración, para gestionar los permisos de forma centralizada.

#### Acceptance Criteria

1. THE Admin Users Interface SHALL display the current role of each regular user in the users list
2. THE Admin Users Interface SHALL provide a control to select the role for regular users in the user edit form with options coordinator and profesor
3. WHEN an Admin changes a regular user role to coordinator, THE Aurora16 SHALL update the user role and display a confirmation message
4. WHEN an Admin changes a regular user role to profesor, THE Aurora16 SHALL update the user role and display a confirmation message
5. THE Admin Users Interface SHALL NOT display role selection for admin users as admins operate independently of the role system
6. THE Aurora16 SHALL validate that role changes are performed only by admin users

### Requirement INT-004-7

**User Story:** Como desarrollador, quiero que la sección de coordinador esté estructurada de forma extensible, para poder agregar nuevas funcionalidades específicas del rol sin necesidad de rediseñar la base.

#### Acceptance Criteria

1. THE Coordinator Section SHALL follow the same namespace and controller organization pattern as the app namespace
2. THE Coordinator Section SHALL use a dedicated layout file that can be customized independently
3. THE Coordinator Section SHALL provide a base controller with common authorization and helper methods
4. THE Coordinator Section SHALL organize views in a dedicated coordinator directory following Rails conventions
5. THE Coordinator Section SHALL document the structure and extension points for future development
