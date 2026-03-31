# Implementation Plan

- [ ] INT-014-BOLT-001: Eliminar placeholders y secciones sin funcionalidad del dashboard
  - Remover el grid de 4 tarjetas placeholder (Gestión de Períodos, Asignación de Docentes, Reportes, Configuración)
  - Remover el mensaje informativo "Sección en desarrollo"
  - Verificar que el dashboard se visualiza correctamente sin estos elementos
  - _Requirements: INT-014-1_

- [ ] INT-014-BOLT-002: Verificar y crear iconos necesarios para las secciones de competencias
- [ ] 2.1 Verificar existencia de iconos requeridos
  - Confirmar que existen `academic_cap.html.erb` y `chevron_down.html.erb`
  - Identificar si faltan `briefcase.html.erb` y `globe.html.erb`
  - _Requirements: INT-014-5_

- [ ] 2.2 Crear iconos faltantes si es necesario
  - Crear `briefcase.html.erb` para Competencias para la Empleabilidad
  - Crear `globe.html.erb` para Ámbitos de Desempeño
  - Seguir el formato y estilo de los iconos existentes
  - _Requirements: INT-014-5_

- [ ] INT-014-BOLT-003: Crear componente reutilizable para secciones de competencias colapsables
  - Crear partial `app/views/coordinator/dashboard/_competency_section.html.erb`
  - Implementar estructura HTML con data attributes para Stimulus controller
  - Incluir header con título, icono, badge de conteo y botón toggle
  - Implementar área de contenido colapsable con data-target
  - Agregar lista de items cuando hay datos
  - Agregar estado vacío cuando no hay datos
  - Aplicar estilos del Aurora16 Design System
  - _Requirements: INT-014-2, INT-014-3, INT-014-4, INT-014-5_

- [ ] INT-014-BOLT-004: Integrar secciones de competencias en el dashboard
  - Agregar nueva sección "Información del Programa" después de la descripción del programa
  - Renderizar partial de Competencias Específicas con datos de `@academic_program.specific_competencies`
  - Renderizar partial de Competencias para la Empleabilidad con datos de `@academic_program.employability_competencies`
  - Renderizar partial de Ámbitos de Desempeño con datos de `@academic_program.performance_scopes`
  - Configurar estado inicial colapsado para todas las secciones
  - Verificar que los conteos se muestran correctamente
  - _Requirements: INT-014-2, INT-014-3_

- [ ] INT-014-BOLT-005: Validar funcionalidad y comportamiento visual
  - Probar expansión y colapso de cada sección
  - Verificar animación suave y rotación de iconos
  - Probar con programa que tiene datos en todas las categorías
  - Probar con programa que tiene categorías vacías
  - Verificar mensajes de estado vacío
  - Confirmar que los conteos coinciden con los datos reales
  - Verificar consistencia visual con el design system
  - _Requirements: INT-014-2, INT-014-3, INT-014-4, INT-014-5_
