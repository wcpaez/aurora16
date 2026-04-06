# Implementation Plan

- [x] INT-016-BOLT-001: Agregar Active Storage attachment al modelo AcademicProgram
  - Agregar `has_one_attached :syllabus_template` al modelo
  - Agregar validaciones de content type (.docx)
  - Agregar validaciones de tamaño (max 10MB)
  - Agregar métodos privados de validación siguiendo patrón de Organization
  - _Requirements: INT-016-1, INT-016-5_

- [x] INT-016-BOLT-002: Escribir tests para el modelo AcademicProgram
  - Crear tests para attachment de syllabus_template
  - Crear tests para validación de content type
  - Crear tests para validación de tamaño
  - Crear tests para detach de template
  - _Requirements: INT-016-5_

- [x] INT-016-BOLT-003: Actualizar controlador de coordinador para permitir gestión de template
- [ ] 3.1 Agregar :syllabus_template a permitted params
  - Modificar método `academic_program_params`
  - Agregar `:syllabus_template` a la lista de parámetros permitidos
  - _Requirements: INT-016-1, INT-016-4_

- [ ] 3.2 Agregar acción remove_template al controlador
  - Crear método `remove_template` en CoordinatorAcademicProgramsController
  - Implementar lógica de purge del attachment
  - Agregar flash message de éxito
  - Redirigir a edit_coordinator_academic_program_path
  - _Requirements: INT-016-2_

- [ ] 3.3 Agregar ruta para remove_template
  - Modificar config/routes.rb
  - Agregar `delete :remove_template` dentro del resource
  - _Requirements: INT-016-2_

- [x] INT-016-BOLT-004: Escribir tests para el controlador de coordinador
  - Crear tests para update con syllabus_template
  - Crear tests para validación de permisos
  - Crear tests para remove_template action
  - Crear tests para autorización de coordinador
  - _Requirements: INT-016-4_

- [x] INT-016-BOLT-005: Actualizar vista del formulario de programa académico
- [ ] 5.1 Agregar sección de plantilla de sílabo al formulario
  - Modificar `app/views/coordinator/academic_programs/_form.html.erb`
  - Agregar nueva sección después de "Ámbitos de Desempeño"
  - Incluir título y descripción explicativa
  - Agregar file_field para syllabus_template con accept .docx
  - _Requirements: INT-016-1, INT-016-6_

- [ ] 5.2 Agregar visualización de plantilla actual
  - Mostrar filename y tamaño si existe template
  - Agregar botón de eliminar con confirmación
  - Mostrar mensaje informativo si no hay template
  - Usar estilos consistentes con formulario de Organization
  - _Requirements: INT-016-2, INT-016-6_

- [ ] 5.3 Agregar help text sobre prioridad de templates
  - Explicar que se usa primero template del programa
  - Indicar fallback a template de organización
  - Usar estilos de info box (bg-blue-50)
  - _Requirements: INT-016-6_

- [ ] INT-016-BOLT-006: Implementar lógica de resolución de templates en GenerateSyllabusDocumentJob
- [ ] 6.1 Crear método resolve_template
  - Agregar método privado `resolve_template(academic_program, organization)`
  - Implementar lógica de prioridad: academic_program → organization → nil
  - Retornar el attachment correspondiente
  - _Requirements: INT-016-3_

- [ ] 6.2 Actualizar método perform para usar template resolution
  - Obtener academic_program desde syllabus
  - Llamar a resolve_template en lugar de usar directamente organization.syllabus_template
  - Manejar caso de template nil con error y toast
  - Agregar logging de template source usado
  - Actualizar todas las referencias a template en el método
  - _Requirements: INT-016-3_

- [ ] INT-016-BOLT-007: Escribir tests de integración para resolución de templates
  - Crear test para uso de template de academic program
  - Crear test para fallback a template de organization
  - Crear test para caso sin template disponible
  - Crear test para logging de template source
  - _Requirements: INT-016-3_

- [ ] INT-016-BOLT-008: Actualizar traducciones en español
  - Agregar mensajes de error para validaciones de template
  - Agregar mensajes de éxito/error para acciones de template
  - Agregar help text para sección de template en formulario
  - Verificar que todos los mensajes estén en config/locales/es.yml
  - _Requirements: INT-016-6_
