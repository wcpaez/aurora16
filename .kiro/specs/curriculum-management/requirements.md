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

1. Cuando Admin_User solicita crear una organización, el sistema debe validar que el nombre sea único y obligatorio
2. Cuando Admin_User crea una organización válida, el sistema debe persistir la organización y retornar confirmación
3. El sistema debe permitir a Admin_User cargar y actualizar logo de la organización en formatos PNG, JPG o SVG
4. Cuando Admin_User carga un logo, el sistema debe validar tamaño máximo de 5MB
5. El sistema debe almacenar logo usando Active Storage y generar variantes optimizadas (thumbnail, medium, large)
6. El sistema debe permitir a Admin_User actualizar información de organizaciones existentes incluyendo logo
7. El sistema debe permitir a Admin_User listar todas las organizaciones del sistema mostrando logo en thumbnail
8. Si Admin_User intenta eliminar una organización con programas académicos asociados, entonces el sistema debe rechazar la operación y mostrar mensaje de error

### Requirement 2: Gestión de Programas Académicos

**User Story:** Como Admin_User, quiero crear y gestionar programas académicos dentro de una organización, para poder definir las ofertas educativas disponibles.

#### Acceptance Criteria

1. Cuando Admin_User crea un programa académico, el sistema debe requerir nombre, código único y organización asociada
2. El sistema debe asociar cada programa académico a exactamente una organización
3. Cuando Admin_User solicita listar programas, el sistema debe mostrar programas agrupados por organización
4. El sistema debe permitir a Admin_User activar o desactivar programas académicos
5. Si Admin_User intenta eliminar un programa con planes de estudio asociados, entonces el sistema debe rechazar la operación

### Requirement 3: Gestión de Planes de Estudio

**User Story:** Como Admin_User, quiero crear y gestionar planes de estudio para programas académicos, para poder definir la estructura curricular oficial con vigencia temporal.

#### Acceptance Criteria

1. Cuando Admin_User crea un plan de estudio, el sistema debe requerir nombre, duración en años, créditos totales, fechas de vigencia y programa académico asociado
2. El sistema debe validar que las fechas de vigencia (active_from, active_until) sean coherentes (active_from < active_until)
3. Cuando Admin_User marca un plan como activo, el sistema debe desactivar automáticamente otros planes activos del mismo programa
4. El sistema debe permitir múltiples planes históricos por programa académico
5. El sistema debe almacenar información de aprobación oficial (approved_by, approval_date)
6. Cuando Admin_User consulta un programa académico, el sistema debe mostrar el plan activo y planes históricos

### Requirement 4: Gestión de Módulos Formativos

**User Story:** Como Admin_User, quiero crear y gestionar módulos formativos dentro de un plan de estudio, para poder estructurar el programa en bloques temáticos.

#### Acceptance Criteria

1. Cuando Admin_User crea un módulo formativo, el sistema debe requerir nombre, posición de ordenamiento y plan de estudio asociado
2. El sistema debe validar que la posición de ordenamiento sea única dentro del plan de estudio
3. El sistema debe ordenar módulos por posición para visualización (position o level)
4. Cuando Admin_User define competencias para un módulo, el sistema debe almacenar las competencias específicas asociadas
5. Si Admin_User intenta eliminar un módulo con unidades didácticas asociadas, entonces el sistema debe rechazar la operación

### Requirement 5: Gestión de Unidades Didácticas

**User Story:** Como Admin_User, quiero crear y gestionar unidades didácticas dentro de módulos formativos, para poder definir los cursos específicos del currículo.

#### Acceptance Criteria

1. Cuando Admin_User crea una unidad didáctica, el sistema debe requerir nombre, código único, módulo formativo y plan de estudio asociados
2. El sistema debe validar que el código de unidad didáctica sea único dentro del plan de estudio
3. El sistema debe almacenar resultados de aprendizaje esperados para cada unidad didáctica
4. El sistema debe permitir especificar el semestre o periodo recomendado para cada unidad

### Requirement 6: Consulta y Visualización de Estructura Curricular

**User Story:** Como Admin_User, quiero visualizar la estructura curricular completa de forma jerárquica, para poder revisar y validar la organización académica.

#### Acceptance Criteria

1. Cuando Admin_User consulta un plan de estudio, el sistema debe mostrar jerarquía completa: plan → módulos → unidades didácticas
2. El sistema debe mostrar para cada módulo: nombre, posición y competencias
3. El sistema debe mostrar para cada unidad didáctica: código, nombre y semestre recomendado
4. El sistema debe calcular y mostrar estadísticas del plan: total de módulos y total de unidades
5. Cuando Admin_User filtra por módulo, el sistema debe mostrar solo unidades didácticas de ese módulo

### Requirement 7: Control de Acceso Administrativo

**User Story:** Como sistema, quiero restringir operaciones de gestión curricular solo a usuarios administradores, para garantizar seguridad y control de cambios.

#### Acceptance Criteria

1. Cuando un usuario sin privilegio admin intenta acceder a funciones de gestión curricular, el sistema debe denegar acceso y retornar error 403
2. El sistema debe verificar user.admin = true antes de permitir operaciones de creación, actualización o eliminación
3. El sistema debe permitir consultas de solo lectura a usuarios autenticados sin privilegio admin
4. El sistema debe registrar en logs todas las operaciones administrativas con identificación del Admin_User
5. Cuando Admin_User realiza cambios en currículo activo, el sistema debe crear registro de auditoría con timestamp y usuario


