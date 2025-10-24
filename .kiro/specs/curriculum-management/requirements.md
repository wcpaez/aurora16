# Requirements Document

## Introduction

El sistema de Gestión Curricular (Curriculum Management) permite a administradores gestionar la estructura académica completa de una institución educativa. Este contexto maneja la jerarquía canónica desde la organización hasta las unidades didácticas individuales, pasando por programas académicos, planes de estudio y módulos formativos. El sistema garantiza la integridad estructural del currículo académico.

## Glossary

- **System**: El sistema de Gestión Curricular de Aurora16
- **Admin_User**: Usuario con privilegio administrativo (user.admin = true)
- **Organization**: Institución educativa (Instituto Superior o Universidad)
- **Academic_Program**: Programa académico ofrecido por la organización (ej: "Desarrollo de Software")
- **Curriculum_Plan**: Plan de estudios oficial de un programa académico con vigencia temporal
- **Modular_Certification**: Módulo formativo que agrupa unidades didácticas relacionadas (también conocido como Módulo Certificable en el contexto educativo)
- **Didactic_Unit**: Unidad didáctica o curso individual dentro de un módulo

## Requirements

### Requirement 1: Gestión de Organizaciones

**User Story:** Como Admin_User, quiero crear y gestionar organizaciones educativas con su logo institucional, para poder establecer la estructura raíz del sistema académico con identidad visual.

#### Acceptance Criteria

1. WHEN Admin_User solicita crear una organización, THE System SHALL validar que el nombre sea único y obligatorio
2. WHEN Admin_User crea una organización válida, THE System SHALL persistir la organización y retornar confirmación
3. THE System SHALL permitir a Admin_User cargar y actualizar logo de la organización en formatos PNG, JPG o SVG
4. WHEN Admin_User carga un logo, THE System SHALL validar tamaño máximo de 5MB y dimensiones mínimas de 200x200 píxeles
5. THE System SHALL almacenar logo usando Active Storage y generar variantes optimizadas (thumbnail, medium, large)
6. THE System SHALL permitir a Admin_User actualizar información de organizaciones existentes incluyendo logo
7. THE System SHALL permitir a Admin_User listar todas las organizaciones del sistema mostrando logo en thumbnail
8. IF Admin_User intenta eliminar una organización con programas académicos asociados, THEN THE System SHALL rechazar la operación y mostrar mensaje de error

### Requirement 2: Gestión de Programas Académicos

**User Story:** Como Admin_User, quiero crear y gestionar programas académicos dentro de una organización, para poder definir las ofertas educativas disponibles.

#### Acceptance Criteria

1. WHEN Admin_User crea un programa académico, THE System SHALL requerir nombre, código único y organización asociada
2. THE System SHALL asociar cada programa académico a exactamente una organización
3. WHEN Admin_User solicita listar programas, THE System SHALL mostrar programas agrupados por organización
4. THE System SHALL permitir a Admin_User activar o desactivar programas académicos
5. IF Admin_User intenta eliminar un programa con planes de estudio asociados, THEN THE System SHALL rechazar la operación

### Requirement 3: Gestión de Planes de Estudio

**User Story:** Como Admin_User, quiero crear y gestionar planes de estudio para programas académicos, para poder definir la estructura curricular oficial con vigencia temporal.

#### Acceptance Criteria

1. WHEN Admin_User crea un plan de estudio, THE System SHALL requerir nombre, duración en años, créditos totales, fechas de vigencia y programa académico asociado
2. THE System SHALL validar que las fechas de vigencia (active_from, active_until) sean coherentes (active_from < active_until)
3. WHEN Admin_User marca un plan como activo, THE System SHALL desactivar automáticamente otros planes activos del mismo programa
4. THE System SHALL permitir múltiples planes históricos por programa académico
5. THE System SHALL almacenar información de aprobación oficial (approved_by, approval_date)
6. WHEN Admin_User consulta un programa académico, THE System SHALL mostrar el plan activo y planes históricos

### Requirement 4: Gestión de Módulos Formativos

**User Story:** Como Admin_User, quiero crear y gestionar módulos formativos dentro de un plan de estudio, para poder estructurar el programa en bloques temáticos.

#### Acceptance Criteria

1. WHEN Admin_User crea un módulo formativo, THE System SHALL requerir nombre, posición de ordenamiento, duración y plan de estudio asociado
2. THE System SHALL validar que la posición de ordenamiento sea única dentro del plan de estudio
3. THE System SHALL ordenar módulos por posición para visualización (position o level)
4. WHEN Admin_User define competencias para un módulo, THE System SHALL almacenar las competencias específicas asociadas
5. THE System SHALL calcular automáticamente créditos totales del módulo sumando créditos de unidades didácticas
6. IF Admin_User intenta eliminar un módulo con unidades didácticas asociadas, THEN THE System SHALL rechazar la operación

### Requirement 5: Gestión de Unidades Didácticas

**User Story:** Como Admin_User, quiero crear y gestionar unidades didácticas dentro de módulos formativos, para poder definir los cursos específicos del currículo.

#### Acceptance Criteria

1. WHEN Admin_User crea una unidad didáctica, THE System SHALL requerir nombre, código único, créditos, horas totales, módulo formativo y plan de estudio asociados
2. THE System SHALL validar que el código de unidad didáctica sea único dentro del plan de estudio
3. THE System SHALL permitir definir prerrequisitos entre unidades didácticas
4. WHEN Admin_User define prerrequisitos, THE System SHALL validar que no se creen dependencias circulares
5. THE System SHALL almacenar resultados de aprendizaje esperados para cada unidad didáctica
6. THE System SHALL permitir especificar el semestre o periodo recomendado para cada unidad
7. WHEN Admin_User actualiza créditos de una unidad, THE System SHALL recalcular automáticamente créditos del módulo padre

### Requirement 6: Consulta y Visualización de Estructura Curricular

**User Story:** Como Admin_User, quiero visualizar la estructura curricular completa de forma jerárquica, para poder revisar y validar la organización académica.

#### Acceptance Criteria

1. WHEN Admin_User consulta un plan de estudio, THE System SHALL mostrar jerarquía completa: plan → módulos → unidades didácticas
2. THE System SHALL mostrar para cada módulo: nombre, posición, duración, créditos totales y competencias
3. THE System SHALL mostrar para cada unidad didáctica: código, nombre, créditos, horas, semestre recomendado y prerrequisitos
4. THE System SHALL calcular y mostrar estadísticas del plan: total de módulos, total de unidades, distribución de créditos por módulo
5. WHEN Admin_User filtra por módulo, THE System SHALL mostrar solo unidades didácticas de ese módulo

### Requirement 7: Control de Acceso Administrativo

**User Story:** Como sistema, quiero restringir operaciones de gestión curricular solo a usuarios administradores, para garantizar seguridad y control de cambios.

#### Acceptance Criteria

1. WHEN un usuario sin privilegio admin intenta acceder a funciones de gestión curricular, THE System SHALL denegar acceso y retornar error 403
2. THE System SHALL verificar user.admin = true antes de permitir operaciones de creación, actualización o eliminación
3. THE System SHALL permitir consultas de solo lectura a usuarios autenticados sin privilegio admin
4. THE System SHALL registrar en logs todas las operaciones administrativas con identificación del Admin_User
5. WHEN Admin_User realiza cambios en currículo activo, THE System SHALL crear registro de auditoría con timestamp y usuario


