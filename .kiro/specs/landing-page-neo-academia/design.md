# Design Document

## Overview

La landing page de Aurora16 será completamente rediseñada siguiendo la filosofía Neo-Academia Institucional con enfoque docente-centrado. La página comunicará que el docente es el protagonista y la IA es su asistente en la planificación académica. La estructura incluye 11 secciones principales que proyectan autoridad académica a través de tipografía serif, paleta slate/negro, espaciado generoso y elementos visuales 3D minimalistas.

### Design Goals

1. **Docente como Protagonista**: Comunicar claramente que el docente guía y la IA asiste
2. **Autoridad Institucional**: Proyectar seriedad académica y credibilidad institucional
3. **Claridad y Simplicidad**: Mensaje directo sin complejidad innecesaria
4. **Elegancia Editorial**: Usar tipografía serif y espaciado generoso para contenido editorial
5. **Flat 2.0**: Aplicar sombras suaves y bordes delgados sin efectos agresivos
6. **Responsive**: Funcionar perfectamente en todos los dispositivos

## Architecture

### Page Structure

La landing page seguirá una estructura vertical de 11 secciones principales:

```
┌─────────────────────────────────────────────┐
│  1. Header / Navigation (sticky)            │
├─────────────────────────────────────────────┤
│  2. Hero Section (centered)                 │
│     ├─ 3D White Sphere                      │
│     ├─ Main Message (centered)              │
│     └─ Two CTAs                             │
├─────────────────────────────────────────────┤
│  3. Institutos Section (logo grid)          │
├─────────────────────────────────────────────┤
│  4. Value Proposition (3 key values)        │
├─────────────────────────────────────────────┤
│  5. Cómo Funciona (4 steps)                 │
├─────────────────────────────────────────────┤
│  6. Funcionalidades (4 feature cards)       │
├─────────────────────────────────────────────┤
│  7. Testimonios (3 testimonial cards)       │
├─────────────────────────────────────────────┤
│  8. Planes (4 pricing tiers)                │
├─────────────────────────────────────────────┤
│  9. CTA Final (motivational)                │
├─────────────────────────────────────────────┤
│  10. Contacto (WhatsApp + Email)            │
├─────────────────────────────────────────────┤
│  11. Footer (institutional)                 │
└─────────────────────────────────────────────┘
```

### Component Hierarchy

```
home.html.erb
├── 1. Header/Navigation (Sticky)
│   ├── Logo Aurora16
│   ├── Navigation Links (8 links)
│   ├── Hamburger Menu (mobile)
│   └── "Iniciar sesión" Button (black)
├── 2. Hero Section (Centered)
│   ├── 3D White Sphere (animated)
│   ├── Main Title (serif): "Tú enseñas. La IA te asiste."
│   ├── Subtitle & Description
│   └── Two CTAs
│       ├── "Iniciar sesión" (black)
│       └── "Crea tu primer sílabo gratis"
├── 3. Institutos Section
│   ├── Section Title (serif)
│   ├── Subtitle
│   └── Logo Grid (2-6 columns responsive)
├── 4. Value Proposition
│   ├── Main Message (serif, centered)
│   └── Three Key Values
│       ├── Value 1: Estandarización académica
│       ├── Value 2: Docente como protagonista
│       └── Value 3: Fortalecimiento institucional
├── 5. Cómo Funciona Section
│   ├── Section Title (serif)
│   └── Four Steps (vertical)
│       ├── Step 1: El docente selecciona
│       ├── Step 2: Da las indicaciones
│       ├── Step 3: La IA transforma
│       └── Step 4: El docente valida
├── 6. Funcionalidades Section
│   ├── Section Header (serif)
│   ├── Subtitle
│   └── Feature Grid (4 cards)
│       ├── Feature 1: Estandarización institucional
│       ├── Feature 2: Contenido estructurado
│       ├── Feature 3: Continuidad sílabo-sesiones
│       └── Feature 4: Ajustes rápidos
├── 7. Testimonios Section
│   ├── Section Title (serif, optional)
│   └── Testimonial Grid (3 cards)
│       ├── Testimonial 1: Producción Agropecuaria
│       ├── Testimonial 2: Diseño y Programación Web
│       └── Testimonial 3: IESTP JCP
├── 8. Planes Section
│   ├── Section Title (serif)
│   └── Pricing Grid (4 tiers)
│       ├── Plan Free
│       ├── Plan Popular (highlighted)
│       ├── Plan Pro
│       └── Plan Organizacional
├── 9. CTA Final Section
│   ├── 3D White Object (small)
│   ├── Title (serif): "Planificar nunca fue tan claro."
│   ├── Subtitle
│   └── CTA Button (black)
├── 10. Contacto Section
│   ├── Title (serif): "Contacto"
│   ├── WhatsApp Button (black)
│   └── Email Link (discrete)
└── 11. Footer
    ├── Logo (monochrome)
    ├── Link Columns (3 columns)
    └── Legal Line (centered)
```

## Components and Interfaces

### 1. Header/Navigation

**Purpose**: Navegación sticky institucional con acceso rápido a todas las secciones

**Visual Design**:
- Background: `bg-white` or `bg-slate-50`
- Border: `border-b border-slate-200`
- Position: `sticky top-0 z-50`
- Logo: Logo actual de Aurora16 ("Aurora16 – Educación Superior con IA") sin cambios
- Links: slate-600 text with slate-900 hover, sans-serif
- CTA: "Iniciar sesión" (black button, variant: :primary)

**Navigation Links** (8 enlaces):
1. Inicio
2. Por qué Aurora16
3. Cómo funciona
4. Funcionalidades
5. Testimonios
6. Planes
7. Institutos
8. Contacto

**Layout**:
```erb
<header class="sticky top-0 z-50 border-b border-slate-200 bg-white">
  <div class="mx-auto flex max-w-7xl items-center justify-between px-4 py-3 md:px-6">
    <!-- Logo Aurora16 (left) -->
    <!-- Navigation Links (center/right) -->
    <!-- "Iniciar sesión" Button (right) -->
    <!-- Hamburger Menu Icon (mobile only) -->
  </div>
</header>
```

**Responsive Behavior**:
- Desktop: Show all navigation links horizontally
- Mobile: Collapse navigation into hamburger menu, keep logo and login button visible in collapsed menu
- Smooth scroll to sections when links clicked

**Interactions**:
- Hover: Links change from slate-600 to slate-900
- Active section: Optional underline or bold state
- Smooth scroll: `scroll-behavior: smooth` for anchor navigation

### 2. Hero Section

**Purpose**: Presentación principal centrada que comunica el mensaje docente-centrado

**Visual Design**:
- Background: `bg-white`
- Layout: Centered (`text-center`)
- Spacing: `py-24 md:py-32` with generous whitespace
- Max width: `max-w-4xl mx-auto`

**3D White Sphere**:
- Element: White 3D sphere with soft shadows
- Animation: Minimal floating animation (subtle up/down movement)
- Inspiration: Google Antigravity immersive visual
- Implementation: CSS/SVG with `transform` and `animation`
- Shadow: `shadow-lg` with soft blur
- Position: Above or integrated with text content

**Content Structure**:
- Main Title (serif, 4xl/5xl): "Tú enseñas. La IA te asiste."
  - Color: slate-900
  - Font: Merriweather (serif)
  - Weight: bold (700)
- Subtitle (sans-serif, xl/2xl): "Una plataforma donde el conocimiento docente guía la inteligencia artificial."
  - Color: slate-700
  - Font: Inter (sans-serif)
- Description (sans-serif, lg): "Genera sílabos y sesiones de aprendizaje basadas en tu orientación en minutos."
  - Color: slate-600
  - Leading: relaxed (1.6-1.8)

**CTAs** (centered, stacked on mobile, inline on desktop):
- Primary: "Iniciar sesión" (black button, variant: :primary)
  - For existing users
  - Links to sign in page
- Secondary: "Crea tu primer sílabo gratis" (black button or outlined)
  - For new users
  - Links to sign up page
  - Slightly more prominent styling

**Animation**:
- Sphere: Continuous subtle floating
- Content: fade-up on load
- Respect `prefers-reduced-motion`

**Important Notes**:
- NO purple color (not an AI component, it's institutional)
- Centered layout, not two-column
- Focus on clarity and simplicity
- Generous whitespace around all elements

### 3. Institutos Section

**Purpose**: Mostrar institutos con planes de estudio disponibles para generar confianza

**Visual Design**:
- Background: `bg-white` or `bg-slate-50`
- Spacing: `py-16`
- Header: Centered, serif title
- Subtitle: Optional, sans-serif, slate-600

**Title**: "Institutos con planes de estudio disponibles"

**Logo Grid**:
- Responsive grid: `grid-cols-2 md:grid-cols-4 lg:grid-cols-6`
- Gap: `gap-8 md:gap-12`
- Logo containers: Minimalist, centered
- Logo treatment: Maintain proportions, optional grayscale filter for uniformity
- Padding: Generous whitespace around each logo

**Animation**:
- Grid: fade-up on viewport entry

**Implementation Notes**:
- Logos should be SVG or high-quality PNG
- Use `object-fit: contain` to maintain proportions
- Consider lazy loading for performance

### 4. Value Proposition Section

**Purpose**: Comunicar el valor institucional y docente-centrado de Aurora16

**Visual Design**:
- Background: `bg-white`
- Spacing: `py-16 md:py-20`
- Layout: Centered, `max-w-4xl mx-auto`

**Main Message** (serif, 2xl/3xl, centered):
"Aurora16 estandariza la planificación docente y fortalece la calidad educativa del instituto, facilitando los procesos institucionales como el licenciamiento."
- Color: slate-900
- Font: Merriweather (serif)
- Weight: semibold (600)

**Three Key Values** (simple structure):
1. **Estandarización académica**
   - Icon: Minimalist slate icon (e.g., CheckCircle, FileCheck)
   - Description: "Sílabos y sesiones siguen criterios uniformes y profesionales"
   
2. **El docente como protagonista**
   - Icon: Minimalist slate icon (e.g., User, GraduationCap)
   - Description: "La IA organiza y acelera la planificación a partir del criterio pedagógico del maestro"
   
3. **Fortalecimiento institucional**
   - Icon: Minimalist slate icon (e.g., Building, Award)
   - Description: "Contribuye directamente a la calidad educativa requerida en procesos como el licenciamiento"

**Layout**: Vertical stack or 3-column grid on desktop
**Typography**: Sans-serif for descriptions
**Colors**: Slate icons and text, NO purple
**Animation**: fade-up on viewport entry

### 5. Cómo Funciona Section

**Purpose**: Explicar el proceso docente-centrado en 4 pasos claros

**Visual Design**:
- Background: `bg-slate-50` or `bg-white`
- Spacing: `py-16`
- Layout: Vertical steps with numbers

**Section Title** (serif, 2xl/3xl, centered):
"Cómo funciona"

**Four Steps** (numbered, vertical layout):

**Step 1**: "El docente selecciona lo esencial"
- Icon: Minimalist slate (e.g., MousePointerClick, CheckSquare)
- Description: "El usuario elige su organización, plan de estudios y unidad didáctica"

**Step 2**: "Da las indicaciones desde su experiencia"
- Icon: Minimalist slate (e.g., MessageSquare, Edit)
- Description: "El docente aporta el enfoque pedagógico y los criterios principales"

**Step 3**: "La IA transforma esas indicaciones en estructura académica"
- Icon: Minimalist slate (e.g., Sparkles, Zap) - but NOT purple
- Description: "Aurora16 organiza la información en un sílabo claro basado en la guía del docente"

**Step 4**: "El docente valida, ajusta y genera sus sesiones"
- Icon: Minimalist slate (e.g., CheckCircle, FileCheck)
- Description: "El docente mantiene siempre el control del contenido"

**Step Design**:
- Number: Large, bold, slate-900
- Title: Sans-serif, bold, slate-900
- Description: Sans-serif, slate-600, leading-relaxed
- Icon: Slate-700, positioned left or above

**Layout**: Vertical stack with generous spacing between steps
**Animation**: fade-up for each step on viewport entry
**Tone**: Human, reinforcing that AI accompanies but teacher is protagonist
**Colors**: NO purple (emphasizes teacher's role, not AI)

### 6. Funcionalidades Section

**Purpose**: Mostrar 4 funcionalidades principales diseñadas para docentes

**Visual Design**:
- Background: `bg-white`
- Spacing: `py-16`
- Header: Centered, serif title

**Section Title** (serif): "Funcionalidades diseñadas para docentes"
**Subtitle** (sans-serif, slate-600): "Todo lo que necesitas para planificar con claridad y calidad."

**Feature Grid**: `grid-cols-1 md:grid-cols-2 lg:grid-cols-4`

**Four Feature Cards**:

1. **Estandarización institucional**
   - Icon: Minimalist slate (e.g., FileCheck, CheckSquare)
   - Description: "Aurora16 genera sílabos y sesiones alineadas al formato y los criterios institucionales"

2. **Contenido estructurado basado en tu guía**
   - Icon: Minimalist slate (e.g., Edit, FileText)
   - Description: "El docente aporta la experiencia y la IA organiza la información sin reemplazar su criterio"

3. **Continuidad entre sílabo y sesiones**
   - Icon: Minimalist slate (e.g., Link, ArrowRight)
   - Description: "La plataforma evita el trabajo doble al generar sesiones coherentes a partir del sílabo validado por el docente"

4. **Ajustes rápidos y mejoras instantáneas**
   - Icon: Minimalist slate (e.g., Zap, RefreshCw)
   - Description: "El docente puede modificar y regenerar partes específicas manteniendo su intención pedagógica"

**Card Design**:
- Border: `border border-slate-200`
- Background: `bg-white`
- Padding: `p-6`
- Shadow: `shadow-sm`
- Border radius: `rounded-xl`
- Icon container: slate-200/60 background, slate-700 icon
- Title: serif, lg size, semibold, slate-900
- Description: sans-serif, sm size, leading-relaxed, slate-600

**Animation**: fade-up for each card on viewport entry
**Colors**: NO purple (following Design System rules)

### 7. Testimonios Section

**Purpose**: Mostrar experiencias reales de docentes para generar confianza

**Visual Design**:
- Background: `bg-white` or `bg-slate-50`
- Spacing: `py-16`
- Header: Optional centered serif title "Testimonios" or "Lo que dicen los docentes"

**Testimonial Grid**: `grid-cols-1 md:grid-cols-3`

**Three Testimonial Cards**:

1. **Docente de Producción Agropecuaria**
   - Quote: "Antes dedicarme a planificar me tomaba horas. Con Aurora16 siento que la plataforma me acompaña: yo pongo la intención pedagógica y la IA me ayuda a organizarlo. Ahora todo es más claro y puedo dedicar más tiempo a mis estudiantes."
   - Attribution: "Docente de Producción Agropecuaria"

2. **Docente de Diseño y Programación Web**
   - Quote: "Lo que más valoro es que no pierdo mi estilo de enseñanza. Yo guío, la IA ordena y mejora la estructura. Mis sílabos tienen más calidad y claridad, sin que yo tenga que empezar desde cero."
   - Attribution: "Docente de Diseño y Programación Web"

3. **Docente del IESTP JCP**
   - Quote: "Aurora16 me da tranquilidad. No solo ahorro tiempo, también siento que la plataforma entiende lo que quiero lograr como docente. Las sesiones salen alineadas, completas y con sentido pedagógico."
   - Attribution: "Docente del IESTP JCP"

**Card Design**:
- Border: `border border-slate-200`
- Background: `bg-white`
- Padding: `p-6`
- Shadow: `shadow-sm`
- Border radius: `rounded-xl`
- Quote: Sans-serif, slate-700, leading-relaxed, italic optional
- Attribution: Sans-serif, slate-600, sm size, bold

**Animation**: fade-up for each card on viewport entry
**Tone**: Human and professional
**Colors**: NO purple

### 8. Planes Section

**Purpose**: Presentar 4 opciones de pricing claras y diferenciadas

**Visual Design**:
- Background: `bg-white`
- Spacing: `py-16`
- Header: Centered, serif title "Planes"

**Pricing Grid**: `grid-cols-1 md:grid-cols-2 lg:grid-cols-4`

**Four Pricing Tiers**:

1. **Plan Free**
   - Title: "Free" (serif)
   - Features:
     - 1 sílabo completo para 1 unidad didáctica
     - Hasta 16 sesiones de aprendizaje
   - CTA: "Crea tu primer sílabo gratis" (black button)

2. **Plan Popular / Plan Plus** (S/.39.90) - HIGHLIGHTED
   - Badge: "Más usado" (small badge at top)
   - Title: "Plan Popular" or "Plan Plus" (serif)
   - Price: "S/.39.90" (large, bold)
   - Features:
     - Hasta 4 unidades didácticas
     - Sesiones asociadas
   - CTA: "Usar este plan" (black button)
   - Visual highlight: Slightly elevated, border emphasis, or subtle background

3. **Plan Pro** (S/.49.90)
   - Title: "Plan Pro" (serif)
   - Price: "S/.49.90" (large, bold)
   - Features:
     - Hasta 6 unidades didácticas
     - Herramientas mejoradas de estructuración y corrección
   - CTA: "Usar plan Pro" (black button)

4. **Plan Organizacional**
   - Title: "Plan Organizacional" (serif)
   - Price: "Contactar" or no price shown
   - Features:
     - Licenciamiento para todos los docentes
     - Estandarización total
     - Personalización de formatos
     - Soporte avanzado
   - CTA: "Contactar para integración" (black button)

**Card Design**:
- Border: `border border-slate-200`
- Background: `bg-white`
- Padding: `p-6 md:p-8`
- Shadow: `shadow-sm`
- Border radius: `rounded-xl`
- Title: serif, xl/2xl size, semibold, slate-900
- Price: sans-serif, 3xl/4xl size, bold, slate-900
- Features: sans-serif, sm size, slate-600, list with checkmarks
- CTA: Black institutional button (variant: :primary)

**Popular Plan Highlight**:
- Border: `border-2 border-slate-300` (thicker)
- Shadow: `shadow-md` (more prominent)
- Optional: Subtle background tint `bg-slate-50`
- Badge: Small pill at top "Más usado" with slate background

**Animation**: fade-up for cards on viewport entry
**Colors**: NO purple (institutional buttons only)

### 9. CTA Final Section

**Purpose**: Llamado a la acción motivador cerca del final

**Visual Design**:
- Background: `bg-white`
- Spacing: `py-16 md:py-20`
- Layout: Centered, `max-w-3xl mx-auto`

**3D White Object**:
- Small 3D white element with soft shadow
- Minimal animation (subtle floating)
- Visual coherence with Hero sphere
- Should not steal focus from CTA

**Content**:
- Title (serif, 2xl/3xl): "Planificar nunca fue tan claro."
  - Color: slate-900
  - Centered
- Subtitle (sans-serif, lg): "Comienza hoy con las herramientas que te ayudan a enseñar mejor."
  - Color: slate-600
  - Centered
- CTA Button: "Crear tu primer sílabo gratis"
  - Black institutional button (variant: :primary)
  - Medium width, centered
  - Links to sign up page

**Animation**: fade-up on viewport entry
**Colors**: NO purple
**Tone**: Motivational, clear, professional

### 10. Contacto Section

**Purpose**: Proporcionar canales de contacto simples y directos

**Visual Design**:
- Background: `bg-white` or `bg-slate-50`
- Spacing: `py-16`
- Layout: Single column, centered

**Section Title** (serif, 2xl): "Contacto"

**Brief Line** (sans-serif, slate-600):
"Estamos aquí para ayudarte. Contáctanos por WhatsApp o correo."

**WhatsApp Button** (primary, centered):
- Black institutional button with WhatsApp icon
- Text: "Escribir por WhatsApp"
- Links to WhatsApp number (e.g., wa.me/51...)

**Email Link** (discrete):
- Icon: Minimalist envelope icon in slate-400
- Text: Email address (e.g., contacto@aurora16.com)
- Color: slate-600 with slate-900 hover
- Positioned below WhatsApp button

**Design**:
- Very clean composition
- Generous whitespace
- Linear icons
- NO purple color
- Professional and accessible tone

**Animation**: fade-up on viewport entry

### 11. Footer

**Purpose**: Información institucional, navegación secundaria y legal

**Visual Design**:
- Background: `bg-white` or `bg-slate-50`
- Border: `border-t border-slate-200`
- Spacing: `py-12`
- Layout: Multi-column grid on desktop, stacked on mobile

**Logo**:
- Small monochrome Aurora16 logo
- Aligned to left (or centered on mobile)

**Link Columns** (3 columns on desktop):

**Column 1**:
- Inicio
- Planes
- Contacto
- Sobre Aurora16

**Column 2**:
- Documentación
- Ayuda
- Iniciar sesión

**Column 3**:
- Términos y condiciones
- Política de privacidad

**Link Styling**:
- Color: slate-600
- Hover: slate-900
- Typography: sans-serif, sm size
- No underline by default, underline on hover

**Legal Line** (centered at bottom):
"© 2025 Aurora16. Todos los derechos reservados."
- Color: slate-600
- Typography: sans-serif, xs/sm size
- Centered

**Design**:
- Sober and organized
- Generous whitespace
- NO strong animations
- NO purple color
- Clean institutional feel

## Data Models

### Page Content Structure

```ruby
# Content will be primarily static ERB with i18n support
# No complex data models needed for landing page

# Localization keys structure (config/locales/es.yml):
landing:
  header:
    nav_links:
      home: "Inicio"
      why: "Por qué Aurora16"
      how: "Cómo funciona"
      features: "Funcionalidades"
      testimonials: "Testimonios"
      plans: "Planes"
      institutes: "Institutos"
      contact: "Contacto"
    cta: "Iniciar sesión"

  hero:
    title: "Tú enseñas. La IA te asiste."
    subtitle: "Una plataforma donde el conocimiento docente guía la inteligencia artificial."
    description: "Genera sílabos y sesiones de aprendizaje basadas en tu orientación en minutos."
    cta_primary: "Iniciar sesión"
    cta_secondary: "Crea tu primer sílabo gratis"

  institutes:
    title: "Institutos con planes de estudio disponibles"
    subtitle: "Planes listos para ser usados por los docentes"
    # Logos will be stored as image assets

  value_proposition:
    title: "Aurora16 estandariza la planificación docente y fortalece la calidad educativa del instituto, facilitando los procesos institucionales como el licenciamiento."
    values:
      standardization:
        title: "Estandarización académica"
        description: "Sílabos y sesiones siguen criterios uniformes y profesionales"
      teacher_centered:
        title: "El docente como protagonista"
        description: "La IA organiza y acelera la planificación a partir del criterio pedagógico del maestro"
      institutional:
        title: "Fortalecimiento institucional"
        description: "Contribuye directamente a la calidad educativa requerida en procesos como el licenciamiento"

  how_it_works:
    title: "Cómo funciona"
    steps:
      step1:
        title: "El docente selecciona lo esencial"
        description: "El usuario elige su organización, plan de estudios y unidad didáctica"
      step2:
        title: "Da las indicaciones desde su experiencia"
        description: "El docente aporta el enfoque pedagógico y los criterios principales"
      step3:
        title: "La IA transforma esas indicaciones en estructura académica"
        description: "Aurora16 organiza la información en un sílabo claro basado en la guía del docente"
      step4:
        title: "El docente valida, ajusta y genera sus sesiones"
        description: "El docente mantiene siempre el control del contenido"

  features:
    title: "Funcionalidades diseñadas para docentes"
    subtitle: "Todo lo que necesitas para planificar con claridad y calidad."
    items:
      standardization:
        title: "Estandarización institucional"
        description: "Aurora16 genera sílabos y sesiones alineadas al formato y los criterios institucionales"
      structured_content:
        title: "Contenido estructurado basado en tu guía"
        description: "El docente aporta la experiencia y la IA organiza la información sin reemplazar su criterio"
      continuity:
        title: "Continuidad entre sílabo y sesiones"
        description: "La plataforma evita el trabajo doble al generar sesiones coherentes a partir del sílabo validado por el docente"
      quick_adjustments:
        title: "Ajustes rápidos y mejoras instantáneas"
        description: "El docente puede modificar y regenerar partes específicas manteniendo su intención pedagógica"

  testimonials:
    title: "Lo que dicen los docentes"
    items:
      testimonial1:
        quote: "Antes dedicarme a planificar me tomaba horas. Con Aurora16 siento que la plataforma me acompaña: yo pongo la intención pedagógica y la IA me ayuda a organizarlo. Ahora todo es más claro y puedo dedicar más tiempo a mis estudiantes."
        attribution: "Docente de Producción Agropecuaria"
      testimonial2:
        quote: "Lo que más valoro es que no pierdo mi estilo de enseñanza. Yo guío, la IA ordena y mejora la estructura. Mis sílabos tienen más calidad y claridad, sin que yo tenga que empezar desde cero."
        attribution: "Docente de Diseño y Programación Web"
      testimonial3:
        quote: "Aurora16 me da tranquilidad. No solo ahorro tiempo, también siento que la plataforma entiende lo que quiero lograr como docente. Las sesiones salen alineadas, completas y con sentido pedagógico."
        attribution: "Docente del IESTP JCP"

  plans:
    title: "Planes"
    tiers:
      free:
        name: "Free"
        price: "Gratis"
        features:
          - "1 sílabo completo para 1 unidad didáctica"
          - "Hasta 16 sesiones de aprendizaje"
        cta: "Crea tu primer sílabo gratis"
      popular:
        name: "Plan Popular"
        price: "S/.39.90"
        badge: "Más usado"
        features:
          - "Hasta 4 unidades didácticas"
          - "Sesiones asociadas"
        cta: "Usar este plan"
      pro:
        name: "Plan Pro"
        price: "S/.49.90"
        features:
          - "Hasta 6 unidades didácticas"
          - "Herramientas mejoradas de estructuración"
          - "Corrección avanzada"
        cta: "Usar plan Pro"
      organizational:
        name: "Plan Organizacional"
        price: "Contactar"
        features:
          - "Licenciamiento para todos los docentes"
          - "Estandarización total"
          - "Personalización de formatos"
          - "Soporte avanzado"
        cta: "Contactar para integración"

  cta_final:
    title: "Planificar nunca fue tan claro."
    subtitle: "Comienza hoy con las herramientas que te ayudan a enseñar mejor."
    cta: "Crear tu primer sílabo gratis"

  contact:
    title: "Contacto"
    subtitle: "Estamos aquí para ayudarte. Contáctanos por WhatsApp o correo."
    whatsapp_button: "Escribir por WhatsApp"
    whatsapp_number: "+51..." # To be configured
    email: "contacto@aurora16.com" # To be configured

  footer:
    legal: "© 2025 Aurora16. Todos los derechos reservados."
    columns:
      column1:
        - "Inicio"
        - "Planes"
        - "Contacto"
        - "Sobre Aurora16"
      column2:
        - "Documentación"
        - "Ayuda"
        - "Iniciar sesión"
      column3:
        - "Términos y condiciones"
        - "Política de privacidad"
```

### Icon Mapping

```ruby
# Icon components from Lucide (via Heroicons or inline SVG)
# All icons should be in slate colors (slate-700, slate-600)
ICONS = {
  # Header
  menu: "M4 6h16M4 12h16M4 18h16", # Hamburger menu
  
  # Hero & CTA
  arrow_right: "M13 7l5 5m0 0l-5 5m5-5H6",
  
  # Value Proposition
  check_circle: "M9 12l2 2 4-4m6 2a9 9 0 11-18 0...",
  user: "M16 7a4 4 0 11-8 0 4 4 0 018 0zM12 14a7 7 0 00-7 7h14a7 7 0 00-7-7z",
  building: "M19 21V5a2 2 0 00-2-2H7a2 2 0 01-2 2v16m14 0h2m-2 0h-5m-9 0H3m2 0h5M9 7h1m-1 4h1m4-4h1m-1 4h1m-5 10v-5a1 1 0 011-1h2a1 1 0 011 1v5m-4 0h4",
  award: "M9 12l2 2 4-4M7.835 4.697a3.42 3.42 0 001.946-.806 3.42 3.42 0 014.438 0 3.42 3.42 0 001.946.806 3.42 3.42 0 013.138 3.138 3.42 3.42 0 00.806 1.946 3.42 3.42 0 010 4.438 3.42 3.42 0 00-.806 1.946 3.42 3.42 0 01-3.138 3.138 3.42 3.42 0 00-1.946.806 3.42 3.42 0 01-4.438 0 3.42 3.42 0 00-1.946-.806 3.42 3.42 0 01-3.138-3.138 3.42 3.42 0 00-.806-1.946 3.42 3.42 0 010-4.438 3.42 3.42 0 00.806-1.946 3.42 3.42 0 013.138-3.138z",
  
  # Cómo Funciona
  mouse_pointer_click: "M15 15l-2 5L9 9l11 4-5 2zm0 0l5 5M7.188 2.239l.777 2.897M5.136 7.965l-2.898-.777M13.95 4.05l-2.122 2.122m-5.657 5.656l-2.12 2.122",
  message_square: "M21 15a2 2 0 01-2 2H7l-4 4V5a2 2 0 012-2h14a2 2 0 012 2z",
  edit: "M11 5H6a2 2 0 00-2 2v11a2 2 0 002 2h11a2 2 0 002-2v-5m-1.414-9.414a2 2 0 112.828 2.828L11.828 15H9v-2.828l8.586-8.586z",
  zap: "M13 10V3L4 14h7v7l9-11h-7z",
  file_check: "M9 12h6m-6 4h6m2 5H7a2 2 0 01-2-2V5a2 2 0 012-2h5.586a1 1 0 01.707.293l5.414 5.414a1 1 0 01.293.707V19a2 2 0 01-2 2z",
  
  # Features
  check_square: "M9 12l2 2 4-4m6 2a9 9 0 11-18 0 9 9 0 0118 0z",
  file_text: "M9 12h6m-6 4h6m2 5H7a2 2 0 01-2-2V5a2 2 0 012-2h5.586a1 1 0 01.707.293l5.414 5.414a1 1 0 01.293.707V19a2 2 0 01-2 2z",
  link: "M13.828 10.172a4 4 0 00-5.656 0l-4 4a4 4 0 105.656 5.656l1.102-1.101m-.758-4.899a4 4 0 005.656 0l4-4a4 4 0 00-5.656-5.656l-1.1 1.1",
  refresh_cw: "M4 4v5h.582m15.356 2A8.001 8.001 0 004.582 9m0 0H9m11 11v-5h-.581m0 0a8.003 8.003 0 01-15.357-2m15.357 2H15",
  
  # Contact
  whatsapp: "M17.472 14.382c-.297-.149-1.758-.867-2.03-.967-.273-.099-.471-.148-.67.15-.197.297-.767.966-.94 1.164-.173.199-.347.223-.644.075-.297-.15-1.255-.463-2.39-1.475-.883-.788-1.48-1.761-1.653-2.059-.173-.297-.018-.458.13-.606.134-.133.298-.347.446-.52.149-.174.198-.298.298-.497.099-.198.05-.371-.025-.52-.075-.149-.669-1.612-.916-2.207-.242-.579-.487-.5-.669-.51-.173-.008-.371-.01-.57-.01-.198 0-.52.074-.792.372-.272.297-1.04 1.016-1.04 2.479 0 1.462 1.065 2.875 1.213 3.074.149.198 2.096 3.2 5.077 4.487.709.306 1.262.489 1.694.625.712.227 1.36.195 1.871.118.571-.085 1.758-.719 2.006-1.413.248-.694.248-1.289.173-1.413-.074-.124-.272-.198-.57-.347m-5.421 7.403h-.004a9.87 9.87 0 01-5.031-1.378l-.361-.214-3.741.982.998-3.648-.235-.374a9.86 9.86 0 01-1.51-5.26c.001-5.45 4.436-9.884 9.888-9.884 2.64 0 5.122 1.03 6.988 2.898a9.825 9.825 0 012.893 6.994c-.003 5.45-4.437 9.884-9.885 9.884m8.413-18.297A11.815 11.815 0 0012.05 0C5.495 0 .16 5.335.157 11.892c0 2.096.547 4.142 1.588 5.945L.057 24l6.305-1.654a11.882 11.882 0 005.683 1.448h.005c6.554 0 11.89-5.335 11.893-11.893a11.821 11.821 0 00-3.48-8.413Z",
  mail: "M3 8l7.89 5.26a2 2 0 002.22 0L21 8M5 19h14a2 2 0 002-2V7a2 2 0 00-2-2H5a2 2 0 00-2 2v10a2 2 0 002 2z"
}
```

## Error Handling

### Missing Translations

```ruby
# Fallback to English if Spanish translation missing
def safe_translate(key, default)
  t(key, default: default)
rescue I18n::MissingTranslationData
  default
end
```

### Missing Images

```ruby
# Use placeholder or skip image if asset missing
<% if image_exists?('hero.png') %>
  <%= image_tag 'hero.png', alt: '...', class: '...' %>
<% end %>
```

### JavaScript Failures

- All animations are CSS-based (no JS required)
- Stimulus controllers are optional enhancements
- Page fully functional without JavaScript

## Testing Strategy

### Visual Regression Testing

1. **Desktop Viewports**
   - 1920x1080 (Full HD)
   - 1440x900 (Laptop)
   - 1280x720 (Small laptop)

2. **Mobile Viewports**
   - 375x667 (iPhone SE)
   - 390x844 (iPhone 12/13)
   - 414x896 (iPhone 11 Pro Max)

3. **Tablet Viewports**
   - 768x1024 (iPad)
   - 1024x768 (iPad landscape)

### Accessibility Testing

1. **Contrast Ratios**
   - Test all text/background combinations
   - Ensure WCAG AA compliance (4.5:1 for normal text)
   - Purple on white must meet minimum contrast

2. **Keyboard Navigation**
   - Tab through all interactive elements
   - Verify focus states are visible
   - Test Enter/Space activation

3. **Screen Reader Testing**
   - Test with VoiceOver (macOS)
   - Verify heading hierarchy
   - Check alt text and aria-labels

### Cross-Browser Testing

- Chrome (latest)
- Firefox (latest)
- Safari (latest)
- Edge (latest)

### Performance Testing

1. **Page Load Metrics**
   - First Contentful Paint < 1.5s
   - Largest Contentful Paint < 2.5s
   - Time to Interactive < 3.5s

2. **Asset Optimization**
   - Images: WebP format with fallbacks
   - CSS: Minified and purged
   - Fonts: Preloaded and subset

### Animation Testing

1. **Reduced Motion**
   - Verify animations disabled with prefers-reduced-motion
   - Test in browser settings
   - Ensure no motion sickness triggers

2. **Performance**
   - Animations should not cause jank
   - 60fps target for all transitions
   - Use transform and opacity only

## Design Tokens Usage

### Colors

```ruby
# Primary institutional colors
primary: slate-900 (#0f172a)
secondary: slate-600 (#475569)

# AI accent (exclusive)
ai: purple-500 (#8627e5)

# Neutral base
neutral: slate-50 to slate-950

# Semantic
success: green-500 (#10b981)
warning: amber-500 (#f59e0b)
error: red-500 (#ef4444)
```

### Typography

```ruby
# Font families
serif: 'Merriweather, Georgia, serif'
sans: 'Inter, system-ui, sans-serif'
mono: 'JetBrains Mono, Fira Code, monospace'

# Font sizes
xs: 12px
sm: 14px
base: 16px
lg: 18px
xl: 20px
2xl: 24px
3xl: 30px
4xl: 36px
5xl: 48px

# Font weights
light: 300
normal: 400
medium: 500
semibold: 600
bold: 700
```

### Spacing

```ruby
# 8px grid system
0: 0px
1: 4px
2: 8px
3: 12px
4: 16px
5: 20px
6: 24px
8: 32px
10: 40px
12: 48px
16: 64px
20: 80px
24: 96px
```

### Shadows

```ruby
# Flat 2.0 shadows
sm: '0 1px 2px 0 rgb(0 0 0 / 0.05)'
default: '0 1px 3px 0 rgb(0 0 0 / 0.1)'
md: '0 4px 6px -1px rgb(0 0 0 / 0.1)'
lg: '0 10px 15px -3px rgb(0 0 0 / 0.1)'

# AI-specific
ai_glow: '0 0 20px rgb(134 39 229 / 0.15)'
ai_glow_strong: '0 20px 60px -20px rgb(134 39 229 / 0.35)'
```

### Border Radius

```ruby
sm: 2px
default: 4px
md: 6px
lg: 8px
xl: 12px
2xl: 16px
3xl: 24px
full: 9999px
```

## Implementation Notes

### Helper Methods to Use

```ruby
# From design_system_helper.rb
button_classes(variant: :primary, size: :lg)
button_classes(variant: :ai, size: :md)
card_classes(padding: :lg, shadow: :md, border: true)
heading_classes(level: 1, serif: true)
text_classes(size: 'xl', color: :muted)
```

### Component Partials to Use

```erb
<%# AI Insight Panel %>
<%= render "components/ai/insight_panel",
    title: "Insight académico generado",
    items: @ai_suggestions,
    action_text: "Aplicar optimización",
    action_url: "#" %>

<%# Feature Card %>
<%= render "components/cards/feature_card",
    icon: "book_open",
    title: "Sílabos estandarizados",
    description: "Formatos institucionales..." %>

<%# Pill Badge %>
<%= render "components/pill",
    text: "Solución académica para universidades" %>
```

### Animation Classes

```css
/* Fade-up animation */
.animate-fade-up {
  animation: fade-up 0.45s cubic-bezier(0.22, 1, 0.36, 1);
}

@keyframes fade-up {
  from {
    opacity: 0;
    transform: translateY(12px);
  }
  to {
    opacity: 1;
    transform: translateY(0);
  }
}

/* Respect reduced motion */
@media (prefers-reduced-motion: reduce) {
  .animate-fade-up {
    animation: none;
  }
}
```

### Responsive Breakpoints

```ruby
# Tailwind breakpoints
sm: 640px   # Small devices
md: 768px   # Medium devices (tablets)
lg: 1024px  # Large devices (desktops)
xl: 1280px  # Extra large devices
2xl: 1536px # 2X extra large devices
```

### SEO Considerations

```erb
<%# Keep existing SEO meta tags %>
<% seo_meta_tags(
  title: "Aurora16 - Plataforma Académica Inteligente",
  description: "Excelencia académica con asistencia inteligente...",
  keywords: "sílabos, educación, IA, planificación académica",
  image: asset_url('og-image.jpg'),
  type: 'website'
) %>

<%# Keep structured data %>
<% structured_data(:organization, { ... }) %>
<% structured_data(:website, { ... }) %>
```

## Design Decisions and Rationales

### 1. Why Serif Typography for Titles?

**Decision**: Use Merriweather serif font for all section titles and headings

**Rationale**: Serif typography projects academic authority and institutional gravitas. It creates a clear distinction from UI elements (sans-serif) and establishes editorial quality. This aligns with the Neo-Academia philosophy of institutional seriousness.

### 2. Why Limit Purple to AI Features Only?

**Decision**: Reserve #8627e5 purple exclusively for AI-powered features

**Rationale**: Creates clear visual hierarchy and helps users immediately identify which features are AI-enhanced. The institutional black/slate palette handles all standard actions, while purple becomes a meaningful signal of intelligent assistance.

### 3. Why Only One Glow Spot?

**Decision**: Limit purple glow effects to maximum 1 per view

**Rationale**: Multiple glows create visual noise and reduce the impact of the AI moment. A single, strategic glow spot draws attention to the most important AI feature without overwhelming the institutional aesthetic.

### 4. Why Flat 2.0 Instead of Magical Effects?

**Decision**: Use soft shadows and thin borders instead of aggressive glows and gradients

**Rationale**: Flat 2.0 aesthetics project professionalism and modernity without the playfulness of the previous "magical" style. Soft shadows provide depth while maintaining institutional seriousness.

### 5. Why Fade-up Animation Only?

**Decision**: Use only fade-up transitions without bounces or complex animations

**Rationale**: Smooth, purposeful animations enhance polish without distraction. Bounce effects and complex motion can feel unprofessional in an institutional context. Fade-up is subtle, elegant, and universally appropriate.

### 6. Why Centered Hero Layout with 3D Sphere?

**Decision**: Use centered layout with 3D white sphere and focused message

**Rationale**: Centered layout creates immediate focus on the core message "Tú enseñas. La IA te asiste." The 3D sphere provides visual interest without distraction, reinforcing the modern, clean aesthetic. This approach is more direct and impactful than a two-column layout, immediately communicating the docente-centrado philosophy.

### 7. Why Generous Whitespace?

**Decision**: Use larger spacing values (8, 10, 12) and generous padding

**Rationale**: Whitespace projects confidence and professionalism. Dense layouts feel cluttered and less authoritative. Generous spacing improves readability and creates a premium, institutional feel.

### 8. Why Black Primary Buttons?

**Decision**: Use slate-900 (black) for all primary CTAs except AI actions

**Rationale**: Black conveys authority, seriousness, and institutional credibility. It's a timeless, professional choice that works across all contexts. Purple is reserved for AI-specific actions to maintain its special meaning.


### 9. Why 11 Sections Instead of Fewer?

**Decision**: Structure landing page with 11 distinct sections covering all aspects

**Rationale**: Each section serves a specific purpose in the user journey: Header (navigation), Hero (value proposition), Institutos (social proof), Value Proposition (institutional benefits), Cómo Funciona (process understanding), Funcionalidades (feature details), Testimonios (user validation), Planes (pricing clarity), CTA Final (conversion), Contacto (accessibility), Footer (information). This comprehensive structure ensures visitors get complete information without overwhelming any single section.

### 10. Why No Purple in Most Sections?

**Decision**: Eliminate purple from Hero, Value Proposition, Cómo Funciona, Features, Testimonios, Planes, Contacto, and Footer

**Rationale**: These sections focus on institutional value and the teacher's role, not AI capabilities. Using purple would dilute its meaning and create visual confusion. By reserving purple exclusively for AI-specific moments (if any), we maintain clear visual hierarchy and reinforce that AI is an assistant, not the protagonist.

### 11. Why Testimonials from Real Teachers?

**Decision**: Include specific, detailed testimonials from teachers in different programs

**Rationale**: Generic testimonials lack credibility. Specific quotes from "Docente de Producción Agropecuaria" and "Docente de Diseño y Programación Web" demonstrate real-world usage across diverse academic contexts. The human, detailed nature of the quotes ("yo pongo la intención pedagógica") reinforces the docente-centrado message and builds trust.

### 12. Why Four Pricing Tiers?

**Decision**: Offer Free, Popular, Pro, and Organizational plans

**Rationale**: Four tiers cover the complete spectrum of user needs: Free (trial/individual teachers), Popular (active individual teachers), Pro (power users), Organizational (institutions). Highlighting "Popular" guides decision-making without being pushy. The progression from free to organizational creates a clear upgrade path.

### 13. Why Separate Institutos Section?

**Decision**: Dedicate a full section to showing institute logos early in the page

**Rationale**: Social proof is critical for institutional adoption. Showing logos of institutes with available study plans immediately after the Hero builds credibility and trust. It answers the implicit question "Who else uses this?" before visitors invest time reading further details.

### 14. Why Minimal Animation (Fade-up Only)?

**Decision**: Use only fade-up animations, no complex transitions or effects

**Rationale**: Institutional audiences expect professionalism, not flashiness. Fade-up animations provide polish and visual interest without distraction. They guide attention naturally as users scroll, while respecting prefers-reduced-motion for accessibility. Complex animations would undermine the serious, academic tone.

### 15. Why WhatsApp as Primary Contact Method?

**Decision**: Feature WhatsApp button prominently with email as secondary

**Rationale**: In Latin American markets, WhatsApp is the dominant communication channel for professional and institutional communication. Making it the primary contact method reduces friction and increases conversion. Email remains available for those who prefer formal channels, but WhatsApp meets users where they already are.
