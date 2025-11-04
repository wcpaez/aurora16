# Requirements Document

## Introduction

Actualización de la landing page de Aurora16 para implementar el estilo Neo-Academia Institucional. La página debe proyectar autoridad académica institucional con acentos estratégicos de IA en morado, eliminando el estilo "mágico" anterior y adoptando una estética sobria, profesional y editorial.

## Glossary

- **Landing Page**: Página principal de aterrizaje de Aurora16 que presenta el producto a nuevos visitantes
- **Neo-Academia Institucional**: Filosofía de diseño que combina autoridad institucional académica con acentos de IA
- **AI Insight Panel**: Panel especializado que muestra sugerencias generadas por IA con glow morado controlado
- **Institutional Palette**: Paleta de colores basada en negro/grafito (slate-900) como color primario
- **Serif Typography**: Tipografía Merriweather para títulos y encabezados que proyecta autoridad académica
- **Flat 2.0**: Estética de sombras suaves y bordes delgados sin efectos agresivos
- **Fade-up Animation**: Animación de entrada suave sin rebotes (0.45s cubic-bezier)
- **Glow Spot**: Efecto de resplandor morado difuminado limitado a 1 por vista

## Requirements

### Requirement 1

**User Story:** Como visitante de la landing page, quiero ver una presentación institucional y profesional de Aurora16, para que perciba la plataforma como una solución académica seria y confiable.

#### Acceptance Criteria

1. WHEN the Landing Page loads, THE System SHALL display a hero section with serif typography (Merriweather) for the main title
2. THE Landing Page SHALL use slate-900 (black/graphite) as the primary color for institutional elements and primary CTAs
3. THE Landing Page SHALL use white and light slate backgrounds to create generous whitespace and breathing room
4. THE Landing Page SHALL apply soft Flat 2.0 shadows (shadow-sm, shadow-md) to cards and elevated elements
5. THE Landing Page SHALL use thin borders (1px, border-slate-200) throughout the interface

### Requirement 2

**User Story:** Como visitante interesado en capacidades de IA, quiero identificar claramente qué funciones están potenciadas por inteligencia artificial, para que comprenda el valor diferencial de la plataforma.

#### Acceptance Criteria

1. WHEN the Landing Page displays AI-powered features, THE System SHALL use purple (#8627e5) exclusively for AI-related elements
2. THE Landing Page SHALL include an AI Insight Panel component with controlled purple glow effect
3. THE Landing Page SHALL display AI badges or indicators on AI-powered features using purple accent color
4. THE Landing Page SHALL limit purple glow spots to a maximum of 1 per view for visual clarity
5. THE Landing Page SHALL NOT use purple color for non-AI primary actions or navigation elements

### Requirement 3

**User Story:** Como visitante que navega la landing page, quiero experimentar transiciones suaves y profesionales, para que la interacción se sienta pulida y moderna sin ser excesiva.

#### Acceptance Criteria

1. WHEN content enters the viewport, THE System SHALL apply fade-up animation with 0.45s duration and cubic-bezier(0.22, 1, 0.36, 1) easing
2. THE Landing Page SHALL disable all animations WHEN the user has prefers-reduced-motion enabled
3. THE Landing Page SHALL NOT use bounce animations or aggressive motion effects
4. THE Landing Page SHALL apply animations sparingly to avoid visual overload
5. THE Landing Page SHALL use smooth hover transitions on interactive elements with appropriate duration

### Requirement 4

**User Story:** Como visitante que lee el contenido de la landing page, quiero una jerarquía visual clara y legible, para que pueda comprender rápidamente la propuesta de valor y las capacidades de la plataforma.

#### Acceptance Criteria

1. THE Landing Page SHALL use serif typography (Merriweather) for all section titles and headings
2. THE Landing Page SHALL use sans-serif typography (Inter) for body text, UI elements, and descriptions
3. THE Landing Page SHALL establish clear visual hierarchy through font size and weight rather than color
4. THE Landing Page SHALL use generous line-height (1.6-1.8) for body text to improve readability
5. THE Landing Page SHALL maintain consistent spacing using the 8px grid system with larger values (8, 10, 12) between sections

### Requirement 5

**User Story:** Como visitante que explora las funcionalidades, quiero ver las capacidades institucionales presentadas de forma clara y estructurada, para que pueda evaluar si la plataforma cumple con mis necesidades académicas.

#### Acceptance Criteria

1. THE Landing Page SHALL display a features section with a grid of institutional capabilities
2. WHEN displaying feature cards, THE System SHALL use slate-colored icons and thin borders with soft shadows
3. THE Landing Page SHALL include features for "Sílabos estandarizados", "Calidad educativa", and "Unidades didácticas"
4. THE Landing Page SHALL present each feature with an icon, title, and concise description
5. THE Landing Page SHALL apply fade-up animation to feature cards as they enter the viewport

### Requirement 6

**User Story:** Como visitante que quiere entender el flujo de trabajo, quiero ver una sección que explique el proceso paso a paso, para que comprenda cómo funciona la plataforma en la práctica.

#### Acceptance Criteria

1. THE Landing Page SHALL include a workflow section with numbered steps explaining the institutional process
2. THE Landing Page SHALL display an example of AI suggestions with a purple "Aplicar" button
3. THE Landing Page SHALL use a two-column layout for workflow content with institutional text on left and AI example on right
4. THE Landing Page SHALL present workflow steps as: "Contexto institucional", "Generación supervisada", "Revisión y auditoría", "Reportes"
5. THE Landing Page SHALL use slate-50 background for the workflow section to create visual separation

### Requirement 7

**User Story:** Como visitante preocupado por la confianza institucional, quiero ver información sobre cumplimiento, gobernanza y acreditación, para que tenga seguridad sobre la seriedad de la plataforma.

#### Acceptance Criteria

1. THE Landing Page SHALL include a trust section highlighting "Cumplimiento", "Gobernanza", and "Acreditación"
2. WHEN displaying trust cards, THE System SHALL use slate-colored icons with shield, building, and file-check symbols
3. THE Landing Page SHALL present each trust pillar with an icon, title, and brief description
4. THE Landing Page SHALL apply consistent card styling with thin borders and soft shadows
5. THE Landing Page SHALL use fade-up animation for trust cards as they enter the viewport

### Requirement 8

**User Story:** Como visitante listo para tomar acción, quiero ver CTAs claros y diferenciados, para que pueda registrarme o iniciar sesión fácilmente.

#### Acceptance Criteria

1. THE Landing Page SHALL display primary CTA buttons in slate-900 (black) with text "Empieza ahora" that links to sign up page
2. THE Landing Page SHALL display secondary CTA buttons with outline style with text "Ingresa" that links to sign in page in hero section
3. THE Landing Page SHALL include a prominent CTA section near the end of the page with gradient background and "Empieza ahora" button
4. THE Landing Page SHALL use purple buttons ONLY for AI-specific actions within AI panels
5. THE Landing Page SHALL include ArrowRight icons in primary CTA buttons for visual direction

### Requirement 9

**User Story:** Como visitante que navega desde dispositivos móviles, quiero que la landing page sea completamente responsive, para que pueda acceder a toda la información sin importar el tamaño de pantalla.

#### Acceptance Criteria

1. THE Landing Page SHALL use responsive grid layouts that adapt from single column on mobile to multi-column on desktop
2. THE Landing Page SHALL adjust typography sizes appropriately for mobile (smaller) and desktop (larger) viewports
3. THE Landing Page SHALL stack hero content vertically on mobile and horizontally on desktop
4. THE Landing Page SHALL maintain readability and touch-friendly interactive elements on mobile devices
5. THE Landing Page SHALL preserve all functionality and content across all viewport sizes

### Requirement 10

**User Story:** Como visitante que usa tecnologías de asistencia, quiero que la landing page sea accesible, para que pueda navegar y comprender el contenido sin barreras.

#### Acceptance Criteria

1. THE Landing Page SHALL meet WCAG AA contrast standards for all text and interactive elements
2. THE Landing Page SHALL include visible focus states on all interactive elements with appropriate color rings
3. THE Landing Page SHALL provide semantic HTML structure with proper heading hierarchy
4. THE Landing Page SHALL include descriptive alt text for all images and icons
5. THE Landing Page SHALL support keyboard navigation for all interactive elements
