# Product Overview

Aurora16 es una aplicación web para gestión curricular y planificación académica de instituciones educativas técnicas.

## Propósito
- Gestión de planes curriculares y certificaciones modulares
- Administración de períodos académicos y ofertas de cursos
- Asignación de docentes a cursos
- Planificación de sesiones de aprendizaje

## Módulos Principales

### Admin - Curriculum Management
Gestión de la estructura curricular:
- **Organizations**: Instituciones educativas
- **Academic Programs**: Programas de estudio (carreras técnicas)
- **Curriculum Plans**: Planes curriculares con vigencia
- **Modular Certifications**: Certificaciones modulares dentro de un plan
- **Didactic Units**: Unidades didácticas (cursos) con créditos y horas

### Admin - Term Delivery
Gestión de la ejecución académica:
- **Academic Periods**: Semestres/ciclos académicos
- **Course Offerings**: Ofertas de cursos por período (secciones)
- **Teaching Assignments**: Asignación de docentes a cursos

### App (Usuarios)
Funcionalidades para docentes:
- **Dashboard**: Vista principal del usuario
- **Courses**: Gestión de cursos asignados (wizard de creación)

## Modelo de Datos

```
Organization
├── Academic Programs
│   └── Curriculum Plans
│       ├── Modular Certifications
│       │   └── Didactic Units
│       └── Didactic Units
└── Academic Periods
    └── Course Offerings
        └── Teaching Assignments → User
```

## Roles de Usuario
- **Admin**: Acceso completo a gestión curricular y de períodos
- **User (Docente)**: Acceso a sus cursos asignados

## Autenticación
- Devise con confirmación por email
- Google OAuth2 para login social

## Características Técnicas
- Rails 8.1 con Hotwire (Turbo + Stimulus)
- PostgreSQL con múltiples bases de datos
- Solid Queue/Cache/Cable
- Active Storage con S3
- Sentry para monitoreo
- Docker + Kamal para deployment
- PWA ready

## Idioma
- Interfaz únicamente en español (es)
- NO generar traducciones en inglés - solo modificar `config/locales/es.yml`
- Timezone: Lima (America/Lima)
