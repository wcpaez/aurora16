# Implementation Plan

- [x] INT-006-BOLT-001: Agregar card de programa académico en dashboard de coordinador
  - Agregar sección de programa académico en la parte superior del dashboard
  - Implementar lógica condicional para mostrar programa o placeholder
  - Aplicar estilos del design system Aurora16
  - Usar safe navigation para evitar errores con valores nil
  - _Requirements: INT-006-1, INT-006-2, INT-006-3_

- [x] INT-006-BOLT-002: Implementar visualización de programa académico asignado
  - Mostrar nombre del programa académico usando `coordinated_program_name`
  - Mostrar código del programa académico si está disponible
  - Agregar icono representativo del programa académico
  - Aplicar estilos neutral del design system para estado normal
  - _Requirements: INT-006-1_

- [x] INT-006-BOLT-003: Implementar placeholder para coordinador sin programa
  - Mostrar mensaje "No tienes un programa académico asignado"
  - Aplicar estilos info del design system para estado informativo
  - Agregar icono informativo
  - Asegurar que el placeholder sea visualmente distinto del estado normal
  - _Requirements: INT-006-2_

- [ ] INT-006-BOLT-004: Agregar tests de request para visualización de programa
- [ ] 4.1 Crear test para coordinador con programa asignado
  - Verificar que el nombre del programa se muestra en la vista
  - Verificar que no hay errores en la respuesta
  - _Requirements: INT-006-1_

- [ ] 4.2 Crear test para coordinador sin programa asignado
  - Verificar que el placeholder se muestra en la vista
  - Verificar que no hay errores en la respuesta
  - _Requirements: INT-006-2_

- [ ] INT-006-BOLT-005: Agregar información adicional del programa
  - Mostrar organización del programa académico
  - Mostrar descripción breve del programa si está disponible
  - Agregar link al detalle del programa (si aplica en futuro)
  - _Requirements: INT-006-1_
