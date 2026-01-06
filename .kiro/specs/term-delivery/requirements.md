# Requirements Document

## Introduction

El dominio de Entrega por Periodo (Term Delivery) gestiona el dictado operativo de cursos por periodo académico dentro de una organización. Este contexto maneja la programación de ofertas de cursos basadas en el currículo canónico definido en Curriculum Management, permitiendo a administradores crear periodos académicos y ofertar unidades didácticas para cada periodo.

Este dominio mantiene una separación clara entre:
- **Currículo Canónico** (Curriculum Management): Define QUÉ se puede enseñar (estructura académica permanente)
- **Operación por Periodo** (Term Delivery): Define CUÁNDO y CÓMO se dicta (instancias operativas temporales)

La asignación docente (TeachingAssignment) no se gestiona en este dominio administrativo. Cuando un docente crea su curso durante el onboarding en el dominio de usuarios, se genera implícitamente la asignación vinculando al docente con una oferta de curso existente.

## Glossary

- **System**: El sistema de Entrega por Periodo de Aurora16
- **Admin_User**: Usuario con privilegio administrativo (user.admin = true)
- **Organization**: Institución educativa que contiene los periodos académicos
- **Academic_Period**: Periodo académico operativo (semestre, trimestre, cuatrimestre) con fechas de inicio y fin
- **Course_Offering**: Oferta de una Didactic_Unit específica en un Academic_Period determinado, representa la instancia operativa de un curso
- **Didactic_Unit**: Unidad didáctica del currículo canónico (definida en Curriculum Management)
- **Curriculum_Plan**: Plan de estudios del cual provienen las unidades didácticas
- **Teaching_Assignment**: Asignación implícita que vincula un docente con un Course_Offering (generada desde el dominio de usuarios durante onboarding)
- **User_Domain**: Dominio externo que gestiona usuarios, autenticación y onboarding de docentes

## Requirements

### Requirement 1: Gestión de Periodos Académicos

**User Story:** Como Admin_User, quiero crear y gestionar periodos académicos dentro de una organización, para poder establecer los ciclos operativos de dictado de cursos.

#### Acceptance Criteria

1. WHEN Admin_User solicita crear un periodo académico, THE System SHALL requerir nombre, código único, fechas de inicio y fin, y organización asociada
2. THE System SHALL validar que la fecha de fin sea posterior a la fecha de inicio del periodo académico
3. THE System SHALL validar que el código del periodo académico sea único dentro de la organización
4. WHILE un periodo académico está activo, THE System SHALL permitir crear ofertas de cursos asociadas
5. THE System SHALL permitir a Admin_User marcar periodos como activos, planificados o finalizados
6. WHEN Admin_User consulta periodos de una organización, THE System SHALL mostrar periodos ordenados por fecha de inicio descendente
7. IF Admin_User intenta eliminar un periodo con ofertas de cursos asociadas, THEN THE System SHALL rechazar la operación y mostrar mensaje de error

### Requirement 2: Gestión de Ofertas de Cursos

**User Story:** Como Admin_User, quiero crear ofertas de cursos basadas en unidades didácticas del currículo, para poder programar qué cursos se dictarán en cada periodo académico.

#### Acceptance Criteria

1. WHEN Admin_User crea una oferta de curso, THE System SHALL requerir periodo académico, unidad didáctica del currículo y código de sección
2. THE System SHALL validar que la combinación de periodo académico, unidad didáctica y código de sección sea única
3. THE System SHALL permitir múltiples ofertas de la misma unidad didáctica en un periodo (diferentes secciones)
4. THE System SHALL almacenar capacidad máxima de estudiantes para cada oferta de curso
5. THE System SHALL permitir especificar modalidad de dictado (presencial, virtual, híbrido) para cada oferta
6. WHEN Admin_User consulta ofertas de un periodo, THE System SHALL mostrar ofertas agrupadas por módulo formativo de origen
7. THE System SHALL mostrar para cada oferta: código de sección, unidad didáctica, capacidad y modalidad
8. IF Admin_User intenta eliminar una oferta con asignaciones docentes asociadas, THEN THE System SHALL rechazar la operación

### Requirement 3: Consulta de Currículo para Ofertas

**User Story:** Como Admin_User, quiero seleccionar unidades didácticas del currículo canónico al crear ofertas, para poder vincular la operación con la estructura académica oficial.

#### Acceptance Criteria

1. WHEN Admin_User crea una oferta de curso, THE System SHALL mostrar selector de unidades didácticas filtrable por plan de estudios activo
2. THE System SHALL mostrar para cada unidad didáctica seleccionable: código, nombre, módulo formativo y créditos
3. THE System SHALL filtrar unidades didácticas por planes de estudio activos de la organización
4. WHEN Admin_User selecciona una unidad didáctica, THE System SHALL copiar información de referencia (código, nombre, créditos) a la oferta

### Requirement 4: Visualización de Programación por Periodo

**User Story:** Como Admin_User, quiero visualizar la programación completa de un periodo académico, para poder revisar y validar la oferta de cursos planificada.

#### Acceptance Criteria

1. WHEN Admin_User consulta un periodo académico, THE System SHALL mostrar resumen con total de ofertas, capacidad total y distribución por modalidad
2. THE System SHALL mostrar ofertas agrupadas por programa académico y módulo formativo
3. THE System SHALL indicar visualmente ofertas sin asignación docente pendiente
4. THE System SHALL calcular y mostrar estadísticas: ofertas totales, ofertas con docente asignado, capacidad total de estudiantes
5. WHEN Admin_User filtra por programa académico, THE System SHALL mostrar solo ofertas de unidades de ese programa

### Requirement 5: Integración con Dominio de Usuarios (Boundary)

**User Story:** Como System, quiero exponer interfaces claras para que el dominio de usuarios pueda vincular docentes con ofertas de cursos, para permitir el onboarding de docentes sin acoplar los dominios.

#### Acceptance Criteria

1. THE System SHALL exponer método para consultar ofertas de curso disponibles para asignación docente
2. THE System SHALL exponer método para registrar asignación docente a una oferta de curso específica
3. WHEN el dominio de usuarios registra una asignación docente, THE System SHALL validar que la oferta de curso exista y esté en periodo activo
4. THE System SHALL almacenar referencia al usuario docente (user_id) en la asignación sin gestionar datos del usuario
5. IF una oferta ya tiene asignación docente, THEN THE System SHALL rechazar nueva asignación y retornar error

### Requirement 6: Control de Acceso Administrativo

**User Story:** Como System, quiero restringir operaciones de gestión de periodos y ofertas solo a usuarios administradores, para garantizar control sobre la programación académica.

#### Acceptance Criteria

1. WHEN un usuario sin privilegio admin intenta acceder a funciones de gestión de periodos u ofertas, THE System SHALL denegar acceso y retornar error 403
2. THE System SHALL verificar user.admin = true antes de permitir operaciones de creación, actualización o eliminación
3. THE System SHALL permitir consultas de solo lectura a usuarios autenticados sin privilegio admin
4. THE System SHALL registrar en logs todas las operaciones administrativas con identificación del Admin_User

