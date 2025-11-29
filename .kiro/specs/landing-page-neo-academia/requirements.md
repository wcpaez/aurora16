# Requirements Document

## Introduction

Rediseño completo de la landing page de Aurora16 para implementar el estilo Neo-Academia Institucional. La página debe proyectar autoridad académica institucional con un enfoque centrado en el docente, eliminando el estilo "mágico" anterior y adoptando una estética sobria, profesional y editorial. La landing incluirá 11 secciones principales que comunican el valor de Aurora16 como plataforma donde el docente es el protagonista y la IA asiste en la planificación académica.

## Glossary

- **Landing Page**: Página principal de aterrizaje de Aurora16 que presenta el producto a nuevos visitantes
- **Neo-Academia Institucional**: Filosofía de diseño que combina autoridad institucional académica con enfoque docente-centrado
- **Institutional Palette**: Paleta de colores basada en negro/grafito (slate-900) como color primario
- **Serif Typography**: Tipografía Merriweather para títulos y encabezados que proyecta autoridad académica
- **Flat 2.0**: Estética de sombras suaves y bordes delgados sin efectos agresivos
- **Fade-up Animation**: Animación de entrada suave sin rebotes (0.45s cubic-bezier)
- **3D Sphere**: Elemento visual 3D blanco con sombras suaves y animación flotante mínima
- **Docente-Centrado**: Enfoque que posiciona al docente como protagonista y la IA como asistente
- **Sticky Header**: Barra de navegación fija que permanece visible al hacer scroll
- **Pricing Tiers**: Niveles de planes (Free, Popular, Pro, Organizacional)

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

### Requirement 11

**User Story:** Como visitante que llega a la landing page, quiero ver un header institucional con navegación clara, para que pueda acceder rápidamente a las secciones que me interesan.

#### Acceptance Criteria

1. THE Landing Page SHALL display a sticky header that remains visible WHEN the user scrolls
2. THE Landing Page SHALL include navigation links to all main sections: Inicio, Por qué Aurora16, Cómo funciona, Funcionalidades, Testimonios, Planes, Institutos, Contacto
3. THE Landing Page SHALL implement smooth scroll behavior WHEN navigation links are clicked
4. THE Landing Page SHALL display an "Iniciar sesión" button in slate-900 (black) in the header
5. WHEN viewed on mobile devices, THE System SHALL collapse navigation into a hamburger menu while keeping logo and login button visible

### Requirement 12

**User Story:** Como visitante que llega al Hero, quiero ver un mensaje claro y centrado que comunique el valor principal de Aurora16, para que entienda inmediatamente que el docente es el protagonista.

#### Acceptance Criteria

1. THE Landing Page SHALL display a centered hero section with white background and generous whitespace
2. THE Landing Page SHALL include a 3D white sphere with soft shadows and minimal floating animation as the central visual element
3. THE Landing Page SHALL display the main title "Tú enseñas. La IA te asiste." using serif typography
4. THE Landing Page SHALL include subtitle "Una plataforma donde el conocimiento docente guía la inteligencia artificial." and description "Genera sílabos y sesiones de aprendizaje basadas en tu orientación en minutos."
5. THE Landing Page SHALL display two centered CTAs: "Iniciar sesión" (black, for existing users) and "Crea tu primer sílabo gratis" (for new users)

### Requirement 13

**User Story:** Como visitante interesado en saber qué institutos usan Aurora16, quiero ver una sección con logos de institutos, para que tenga confianza en la adopción de la plataforma.

#### Acceptance Criteria

1. THE Landing Page SHALL include a section titled "Institutos con planes de estudio disponibles" using serif typography
2. THE Landing Page SHALL display institute logos in a responsive grid from 2 columns (mobile) to 6 columns (desktop)
3. THE Landing Page SHALL center logos within minimalist containers with generous whitespace
4. THE Landing Page SHALL maintain logo proportions and MAY display them in grayscale for aesthetic uniformity
5. THE Landing Page SHALL apply fade-up animation to the logo grid

### Requirement 14

**User Story:** Como visitante que quiere entender el valor institucional, quiero ver una sección de Value Proposition clara, para que comprenda cómo Aurora16 fortalece la calidad educativa.

#### Acceptance Criteria

1. THE Landing Page SHALL display a centered value proposition section with white background
2. THE Landing Page SHALL include the main message "Aurora16 estandariza la planificación docente y fortalece la calidad educativa del instituto, facilitando los procesos institucionales como el licenciamiento." using serif typography
3. THE Landing Page SHALL present three key values: (1) Estandarización académica, (2) Docente como protagonista, (3) Fortalecimiento institucional
4. THE Landing Page SHALL use sans-serif typography for value descriptions with minimalist slate icons
5. THE Landing Page SHALL NOT use purple color in this section as it is not an AI component

### Requirement 15

**User Story:** Como visitante que quiere entender el proceso, quiero ver una sección "Cómo Funciona" con pasos claros, para que comprenda el flujo docente-centrado de la plataforma.

#### Acceptance Criteria

1. THE Landing Page SHALL include a "Cómo Funciona" section with 4 numbered steps in vertical layout
2. THE Landing Page SHALL present Step 1: "El docente selecciona lo esencial" (organization, study plan, didactic unit)
3. THE Landing Page SHALL present Step 2: "Da las indicaciones desde su experiencia" (pedagogical approach)
4. THE Landing Page SHALL present Step 3: "La IA transforma esas indicaciones en estructura académica"
5. THE Landing Page SHALL present Step 4: "El docente valida, ajusta y genera sus sesiones"
6. THE Landing Page SHALL use minimalist slate icons for each step with clear sans-serif typography
7. THE Landing Page SHALL NOT use purple color as this section emphasizes the teacher's role

### Requirement 16

**User Story:** Como visitante que evalúa funcionalidades, quiero ver una sección Features con 4 capacidades principales, para que entienda qué ofrece la plataforma.

#### Acceptance Criteria

1. THE Landing Page SHALL display a Features section titled "Funcionalidades diseñadas para docentes" with subtitle "Todo lo que necesitas para planificar con claridad y calidad."
2. THE Landing Page SHALL present 4 feature cards in a symmetric layout: (1) Estandarización institucional, (2) Contenido estructurado basado en tu guía, (3) Continuidad entre sílabo y sesiones, (4) Ajustes rápidos y mejoras instantáneas
3. THE Landing Page SHALL use thin borders (slate-200), soft shadows, and minimalist slate icons for feature cards
4. THE Landing Page SHALL apply fade-up animation to feature cards
5. THE Landing Page SHALL NOT use purple color following Design System rules

### Requirement 17

**User Story:** Como visitante que busca validación social, quiero ver testimonios reales de docentes, para que tenga confianza en la experiencia de otros usuarios.

#### Acceptance Criteria

1. THE Landing Page SHALL display a Testimonios section with 3 testimonial cards
2. THE Landing Page SHALL include testimonial from "Docente de Producción Agropecuaria" stating: "Antes dedicarme a planificar me tomaba horas. Con Aurora16 siento que la plataforma me acompaña: yo pongo la intención pedagógica y la IA me ayuda a organizarlo. Ahora todo es más claro y puedo dedicar más tiempo a mis estudiantes."
3. THE Landing Page SHALL include testimonial from "Docente de Diseño y Programación Web" stating: "Lo que más valoro es que no pierdo mi estilo de enseñanza. Yo guío, la IA ordena y mejora la estructura. Mis sílabos tienen más calidad y claridad, sin que yo tenga que empezar desde cero."
4. THE Landing Page SHALL include testimonial from "Docente del IESTP JCP" stating: "Aurora16 me da tranquilidad. No solo ahorro tiempo, también siento que la plataforma entiende lo que quiero lograr como docente. Las sesiones salen alineadas, completas y con sentido pedagógico."
5. THE Landing Page SHALL display testimonials in a 3-column grid (desktop) or single column (mobile) with slate-200 borders and soft shadows

### Requirement 18

**User Story:** Como visitante que quiere conocer opciones de pricing, quiero ver una sección de Planes clara, para que pueda elegir la opción que mejor se adapte a mis necesidades.

#### Acceptance Criteria

1. THE Landing Page SHALL display a Planes section with 4 pricing tier cards
2. THE Landing Page SHALL include "Free" plan: 1 complete syllabus for 1 didactic unit, up to 16 learning sessions, CTA "Crea tu primer sílabo gratis"
3. THE Landing Page SHALL include "Plan Popular/Plus" (S/.39.90): up to 4 didactic units with sessions, badge "Más usado", CTA "Usar este plan", visually highlighted as recommended
4. THE Landing Page SHALL include "Plan Pro" (S/.49.90): up to 6 didactic units with improved structuring tools, CTA "Usar plan Pro"
5. THE Landing Page SHALL include "Plan Organizacional": licensing for all teachers, full standardization, format customization, advanced support, CTA "Contactar para integración"
6. THE Landing Page SHALL use thin slate-200 borders, soft shadows, serif titles, sans-serif descriptions, and black institutional buttons

### Requirement 19

**User Story:** Como visitante que quiere contactar a Aurora16, quiero ver una sección de Contacto simple, para que pueda comunicarme fácilmente por WhatsApp o email.

#### Acceptance Criteria

1. THE Landing Page SHALL display a Contacto section with serif title and single-column layout
2. THE Landing Page SHALL include a centered black institutional button with WhatsApp icon and text "Escribir por WhatsApp"
3. THE Landing Page SHALL display institutional email as a discrete link with minimalist slate-400 icon
4. THE Landing Page SHALL use clean composition with generous whitespace and fade-up animation
5. THE Landing Page SHALL NOT use purple color maintaining professional and accessible tone

### Requirement 20

**User Story:** Como visitante cerca del final de la página, quiero ver un CTA Final motivador, para que me sienta inspirado a comenzar con Aurora16.

#### Acceptance Criteria

1. THE Landing Page SHALL display a CTA Final section with white background and generous whitespace
2. THE Landing Page SHALL include serif title "Planificar nunca fue tan claro." and sans-serif subtitle "Comienza hoy con las herramientas que te ayudan a enseñar mejor."
3. THE Landing Page SHALL display a centered black institutional button "Crear tu primer sílabo gratis" with medium width
4. THE Landing Page SHALL include a small 3D white object with soft shadow and minimal animation for visual coherence with Hero
5. THE Landing Page SHALL apply fade-up animation without using purple color

### Requirement 21

**User Story:** Como visitante al final de la página, quiero ver un Footer institucional organizado, para que pueda acceder a información legal y enlaces adicionales.

#### Acceptance Criteria

1. THE Landing Page SHALL display a Footer with white or slate-50 background and slate-200 top border
2. THE Landing Page SHALL include small monochrome Aurora16 logo aligned to the left
3. THE Landing Page SHALL organize links in columns: Column 1 (Inicio, Planes, Contacto, Sobre Aurora16), Column 2 (Documentación, Ayuda, Iniciar sesión), Column 3 (Términos y condiciones, Política de privacidad)
4. THE Landing Page SHALL use slate-600 links with slate-900 hover state and sans-serif typography
5. THE Landing Page SHALL display centered legal line "© 2025 Aurora16. Todos los derechos reservados." at the bottom
6. THE Landing Page SHALL maintain sober design with generous whitespace without strong animations or purple color
