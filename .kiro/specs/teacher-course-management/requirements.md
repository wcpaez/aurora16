# Requirements Document

## Introduction

Este documento define los requisitos para el feature de gestión de cursos para profesores en Aurora16. El feature permite a los usuarios (profesores) crear y gestionar sus cursos a partir de Unidades Didácticas, con un flujo de creación tipo wizard y navegación rápida entre cursos activos.

## Glossary

- **Sistema**: La aplicación Aurora16
- **Usuario**: Un profesor autenticado que utiliza la plataforma
- **Curso**: Una instancia de enseñanza creada por el usuario, vinculada a una Unidad Didáctica, Organización y Periodo Académico (representado por TeachingAssignment + CourseOffering)
- **Unidad Didáctica**: El contenido curricular base del cual se deriva un curso (DidacticUnit)
- **Organización**: La institución educativa a la que pertenece el curso
- **Periodo Académico**: El ciclo temporal en el que se dicta el curso (AcademicPeriod)
- **Curso Activo**: Un curso cuyo periodo académico tiene status "active"
- **Curso Finalizado**: Un curso cuyo periodo académico tiene status "finished"
- **Wizard**: Flujo de creación paso a paso con progreso visual
- **Dashboard**: La página principal del usuario en `/app`

## Requirements

### Requirement 1: Dashboard de Cursos

**User Story:** As a profesor, I want to ver mis cursos al entrar al dashboard, so that pueda acceder rápidamente a mi trabajo diario.

#### Acceptance Criteria

1. WHEN el Usuario accede a la ruta raíz `/`, THE Sistema SHALL mostrar la lista de cursos del Usuario ordenados por periodo académico más reciente.
2. WHILE el Usuario tiene cursos activos, THE Sistema SHALL mostrar los cursos activos en una sección destacada separada de los cursos finalizados.
3. WHEN el Usuario no tiene ningún curso creado, THE Sistema SHALL mostrar un empty state con ilustración, mensaje descriptivo y botón para crear el primer curso.
4. THE Sistema SHALL mostrar para cada curso: nombre de la Unidad Didáctica, nombre de la Organización, nombre del Periodo Académico y estado (activo/finalizado).

### Requirement 2: Wizard de Creación de Curso - Estructura

**User Story:** As a profesor, I want to crear un curso mediante un wizard paso a paso, so that el proceso sea claro y guiado.

#### Acceptance Criteria

1. THE Sistema SHALL presentar el wizard de creación con pasos numerados en disposición vertical.
2. THE Sistema SHALL mostrar el progreso visual del wizard conforme el Usuario completa cada paso.
3. THE Sistema SHALL permitir al Usuario navegar hacia atrás a pasos anteriores ya completados.
4. THE Sistema SHALL deshabilitar la navegación hacia pasos posteriores hasta que el paso actual esté completo.

### Requirement 3: Wizard Paso 1 - Selección de Organización

**User Story:** As a profesor, I want to seleccionar la organización para mi curso, so that el curso quede asociado a la institución correcta.

#### Acceptance Criteria

1. WHEN el Usuario inicia el wizard de creación, THE Sistema SHALL mostrar todas las Organizaciones disponibles con su nombre y logo.
2. WHEN el Usuario selecciona una Organización, THE Sistema SHALL marcar visualmente la selección y habilitar el avance al siguiente paso.
3. IF no existen Organizaciones en el sistema, THEN THE Sistema SHALL mostrar un mensaje informativo indicando que no hay organizaciones disponibles.

### Requirement 4: Wizard Paso 2 - Selección de Periodo Académico

**User Story:** As a profesor, I want to seleccionar el periodo académico activo, so that mi curso se asocie al ciclo temporal correcto.

#### Acceptance Criteria

1. WHEN el Usuario completa el Paso 1, THE Sistema SHALL mostrar únicamente los Periodos Académicos con status "active" de la Organización seleccionada.
2. WHEN el Usuario selecciona un Periodo Académico, THE Sistema SHALL marcar visualmente la selección y habilitar el avance al siguiente paso.
3. IF la Organización seleccionada no tiene Periodos Académicos activos, THEN THE Sistema SHALL mostrar un mensaje claro indicando "Esta organización no tiene periodos académicos activos en este momento".

### Requirement 5: Wizard Paso 3 - Selección de Unidad Didáctica

**User Story:** As a profesor, I want to seleccionar la unidad didáctica para mi curso, so that el contenido curricular quede definido.

#### Acceptance Criteria

1. WHEN el Usuario completa el Paso 2, THE Sistema SHALL mostrar las Unidades Didácticas disponibles para el Periodo Académico seleccionado.
2. THE Sistema SHALL mostrar para cada Unidad Didáctica: nombre, código y nombre del Plan Curricular al que pertenece.
3. WHEN el Usuario selecciona una Unidad Didáctica, THE Sistema SHALL marcar visualmente la selección y habilitar la confirmación final.
4. IF el Periodo Académico seleccionado no tiene Unidades Didácticas habilitadas, THEN THE Sistema SHALL mostrar un mensaje claro indicando "No hay unidades didácticas disponibles para este periodo".
5. WHEN el Usuario confirma la creación, THE Sistema SHALL crear el CourseOffering y TeachingAssignment correspondientes y redirigir al Usuario a la vista del curso creado.

### Requirement 6: Vista de Curso (Show Page)

**User Story:** As a profesor, I want to ver los detalles de mi curso claramente, so that siempre sepa el contexto de donde estoy trabajando.

#### Acceptance Criteria

1. THE Sistema SHALL mostrar en la vista del curso: nombre de la Organización con logo, nombre del Periodo Académico con fechas, y nombre de la Unidad Didáctica con código.
2. THE Sistema SHALL mostrar el estado del curso (activo/finalizado) de forma prominente.
3. THE Sistema SHALL incluir breadcrumbs que permitan al Usuario navegar de regreso al dashboard.

### Requirement 7: Navegación Rápida entre Cursos

**User Story:** As a profesor, I want to cambiar rápidamente entre mis cursos activos, so that pueda gestionar múltiples cursos en el día de forma eficiente.

#### Acceptance Criteria

1. WHILE el Usuario está dentro de la vista de un curso, THE Sistema SHALL mostrar un dropdown en el header que liste los cursos activos del Usuario.
2. WHEN el Usuario selecciona un curso del dropdown, THE Sistema SHALL navegar inmediatamente a la vista de ese curso.
3. THE Sistema SHALL mostrar en el dropdown: nombre de la Unidad Didáctica y nombre de la Organización para cada curso.
4. THE Sistema SHALL resaltar visualmente el curso actual en el dropdown.
5. IF el Usuario no está dentro de la vista de un curso, THEN THE Sistema SHALL ocultar el dropdown de navegación rápida.

### Requirement 8: Identificación Visual de Estado de Cursos

**User Story:** As a profesor, I want to identificar fácilmente el estado de mis cursos, so that pueda enfocarme en los cursos activos.

#### Acceptance Criteria

1. THE Sistema SHALL mostrar los cursos activos con un indicador visual distintivo (badge verde "Activo").
2. THE Sistema SHALL mostrar los cursos finalizados con un indicador visual diferenciado (badge gris "Finalizado").
3. WHILE el Usuario visualiza la lista de cursos, THE Sistema SHALL agrupar los cursos activos antes que los cursos finalizados.
