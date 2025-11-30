# Requirements Document

## Introduction

Este documento define los requisitos para implementar mejoras SEO en la página de inicio (landing page) de Aurora16. Las optimizaciones se enfocan en tres secciones clave: Institutos con planes de estudio disponibles, Testimonios de docentes, y Confianza institucional. El objetivo es mejorar la indexabilidad, el posicionamiento en motores de búsqueda y la experiencia del usuario mediante la implementación de atributos semánticos, datos estructurados Schema.org, URLs limpias y optimización de recursos.

## Glossary

- **SEO (Search Engine Optimization)**: Optimización para motores de búsqueda que mejora la visibilidad y el ranking de una página web
- **Schema.org**: Vocabulario de datos estructurados que ayuda a los motores de búsqueda a entender el contenido de una página
- **Microdatos**: Formato de marcado HTML que utiliza atributos específicos para anidar metadatos dentro del contenido existente
- **Alt Text**: Texto alternativo descriptivo para imágenes que mejora la accesibilidad y el SEO
- **URL Limpia**: URL legible y descriptiva sin parámetros innecesarios (ej: /confianza/cumplimiento en lugar de /page?id=123)
- **Metadescripción**: Resumen breve (80-150 caracteres) que aparece en los resultados de búsqueda
- **Jerarquía Semántica**: Estructura correcta de encabezados HTML (h1, h2, h3) que organiza el contenido de manera lógica
- **Aurora16**: Sistema de aplicación web para generación de sílabos educativos con IA
- **Landing Page**: Página de inicio principal de Aurora16 ubicada en app/views/pages/home.html.erb
- **I.E.S.T.P. Jaime Cerrón Palomino**: Instituto de Educación Superior Tecnológico Público ubicado en Chongos Bajo, Chupaca

## Requirements

### Requirement 1

**User Story:** Como motor de búsqueda, quiero indexar correctamente la sección de institutos con atributos semánticos optimizados, para que los usuarios puedan encontrar información sobre instituciones educativas asociadas con Aurora16

#### Acceptance Criteria

1. WHEN the system renders the institutes section THEN the system SHALL include descriptive alt attributes for all institute logos with the format "Logo del [nombre completo del instituto] – [ubicación]"
2. WHEN the system displays an institute card THEN the system SHALL use an h3 heading tag with optimized text following the pattern "[Nombre del Instituto] – Planificación con Aurora16"
3. WHEN the system renders institute logos THEN the system SHALL serve images in optimized formats (PNG or WebP) with maximum file size suitable for web performance
4. WHEN the system displays the institutes section THEN the system SHALL ensure all content loads in visible HTML without depending solely on JavaScript for rendering
5. WHEN the system renders institute cards THEN the system SHALL include semantic article tags to properly structure each institute entry

### Requirement 2

**User Story:** Como motor de búsqueda, quiero procesar testimonios de docentes con microdatos Schema.org del tipo Review, para que los usuarios puedan ver valoraciones estructuradas en los resultados de búsqueda

#### Acceptance Criteria

1. WHEN the system renders a testimonial THEN the system SHALL include Schema.org Review microdata with author field containing the teacher's name
2. WHEN the system renders a testimonial THEN the system SHALL include Schema.org Review microdata with reviewBody field containing the complete testimonial text
3. WHEN the system renders a testimonial THEN the system SHALL include Schema.org Review microdata with itemReviewed field set to "Aurora16"
4. WHEN the system displays a testimonial avatar THEN the system SHALL include descriptive alt text with the format "Foto del docente que brinda el testimonio"
5. WHEN the system renders testimonial avatars THEN the system SHALL optimize images to maximum dimensions of 128×128 pixels to reduce file weight

### Requirement 3

**User Story:** Como motor de búsqueda, quiero indexar las páginas de pilares institucionales con URLs limpias y datos estructurados, para que los usuarios puedan encontrar información detallada sobre cumplimiento, gobernanza y acreditación

#### Acceptance Criteria

1. WHEN the system renders the trust section cards THEN the system SHALL use h3 heading tags with optimized text: "Cumplimiento normativo", "Gobernanza institucional", and "Acreditación y calidad"
2. WHEN the system renders trust section links THEN the system SHALL use clean URL architecture: /confianza/cumplimiento, /confianza/gobernanza, and /confianza/acreditacion
3. WHEN the system creates individual trust detail pages THEN the system SHALL include a unique optimized h1 heading for each page
4. WHEN the system renders trust detail pages THEN the system SHALL include internal meta descriptions between 80-150 characters
5. WHEN the system renders trust detail pages THEN the system SHALL include Schema.org Article structured data with headline, description, author ("Aurora16"), and publisher fields including the official Aurora16 logo
6. WHEN the system renders trust detail pages THEN the system SHALL structure content with h2 headings for main sections and h3 headings for subtopics to improve scannability
7. WHEN the system renders trust section links THEN the system SHALL use rel="follow" attribute to ensure search engines follow the links

### Requirement 4

**User Story:** Como motor de búsqueda, quiero procesar páginas con jerarquía semántica correcta y sin duplicados, para que pueda indexar el contenido de manera eficiente y precisa

#### Acceptance Criteria

1. WHEN the system renders any page THEN the system SHALL include exactly one h1 heading per page
2. WHEN the system renders page content THEN the system SHALL use h2 headings for main sections following the h1
3. WHEN the system renders subsections THEN the system SHALL use h3 headings for subtopics following h2 headings
4. WHEN the system renders content THEN the system SHALL avoid duplicate heading text within the same page
5. WHEN the system renders any page THEN the system SHALL ensure all content loads in visible HTML without depending solely on JavaScript for core content rendering

### Requirement 5

**User Story:** Como usuario final, quiero que las páginas carguen rápidamente con recursos optimizados, para que pueda acceder a la información sin demoras significativas

#### Acceptance Criteria

1. WHEN the system serves institute logos THEN the system SHALL deliver images in PNG or WebP format with optimized file size for web performance
2. WHEN the system serves testimonial avatars THEN the system SHALL resize images to maximum dimensions of 128×128 pixels
3. WHEN the system renders images THEN the system SHALL include width and height attributes to prevent layout shift during page load
4. WHEN the system serves images THEN the system SHALL implement lazy loading for images below the fold to improve initial page load time
5. WHEN the system renders the landing page THEN the system SHALL ensure total page load time meets acceptable performance standards for user experience

### Requirement 6

**User Story:** Como desarrollador, quiero crear controladores y vistas para las páginas de detalle de confianza institucional, para que los usuarios puedan acceder a información completa sobre cada pilar institucional

#### Acceptance Criteria

1. WHEN a user navigates to /confianza/cumplimiento THEN the system SHALL render a dedicated page with detailed compliance information
2. WHEN a user navigates to /confianza/gobernanza THEN the system SHALL render a dedicated page with detailed governance information
3. WHEN a user navigates to /confianza/acreditacion THEN the system SHALL render a dedicated page with detailed accreditation information
4. WHEN the system renders trust detail pages THEN the system SHALL use a consistent layout template with proper semantic HTML structure
5. WHEN the system renders trust detail pages THEN the system SHALL include breadcrumb navigation to improve user experience and SEO

### Requirement 7

**User Story:** Como administrador de contenido, quiero gestionar las traducciones de los nuevos contenidos SEO en español, para que toda la información esté disponible en el idioma principal de la aplicación

#### Acceptance Criteria

1. WHEN the system renders SEO-optimized content THEN the system SHALL retrieve all text from i18n translation files in Spanish (es.yml)
2. WHEN the system adds new SEO content THEN the system SHALL define translation keys following the existing naming convention (e.g., landing.institutes.seo_title)
3. WHEN the system renders trust detail pages THEN the system SHALL use translation keys for all headings, descriptions, and meta information
4. WHEN the system renders Schema.org structured data THEN the system SHALL use translated content from i18n files for all text fields
5. WHEN the system renders alt text for images THEN the system SHALL retrieve descriptive text from i18n translation files
