# Design Document

## Overview

La landing page de Aurora16 será rediseñada siguiendo la filosofía Neo-Academia Institucional: una base institucional sobria con acentos estratégicos de IA en morado. La página proyectará autoridad académica a través de tipografía serif, paleta slate/negro, y espaciado generoso, mientras que las capacidades de IA se destacarán con el color morado exclusivo.

### Design Goals

1. **Autoridad Institucional**: Proyectar seriedad académica y credibilidad institucional
2. **Distinción Clara de IA**: Identificar visualmente las funciones potenciadas por IA
3. **Elegancia Editorial**: Usar tipografía serif y espaciado generoso para contenido editorial
4. **Flat 2.0**: Aplicar sombras suaves y bordes delgados sin efectos agresivos
5. **Responsive**: Funcionar perfectamente en todos los dispositivos

## Architecture

### Page Structure

La landing page seguirá una estructura vertical de secciones:

```
┌─────────────────────────────────────────────┐
│  Header / Navigation (sticky)               │
├─────────────────────────────────────────────┤
│  Hero Section (two-column)                  │
│  ├─ Editorial Content (left)                │
│  └─ AI Insight Panel (right, with glow)     │
├─────────────────────────────────────────────┤
│  Features Section (3-column grid)           │
├─────────────────────────────────────────────┤
│  Workflow Section (two-column)              │
│  ├─ Process Steps (left)                    │
│  └─ AI Example (right)                      │
├─────────────────────────────────────────────┤
│  Trust Section (3-column grid)              │
├─────────────────────────────────────────────┤
│  CTA Section (gradient background)          │
├─────────────────────────────────────────────┤
│  Footer                                     │
└─────────────────────────────────────────────┘
```

### Component Hierarchy

```
home.html.erb
├── Header/Navigation
│   ├── Logo (slate-900 background)
│   ├── Navigation Links
│   └── Primary CTA Button (black)
├── Hero Section
│   ├── Editorial Column
│   │   ├── Pill Badge
│   │   ├── Serif Title
│   │   ├── Body Text
│   │   ├── CTA Buttons
│   │   └── Feature List
│   └── AI Insight Panel (with glow spot)
├── Features Section
│   ├── Section Header (serif)
│   └── Feature Grid (3 cards)
│       ├── Feature Card 1
│       ├── Feature Card 2
│       └── Feature Card 3
├── Workflow Section
│   ├── Process Column
│   │   ├── Section Title (serif)
│   │   └── Numbered Steps
│   └── AI Example Card
│       ├── Example Text
│       └── Purple Apply Button
├── Trust Section
│   ├── Section Header (serif)
│   └── Trust Grid (3 cards)
│       ├── Trust Card 1
│       ├── Trust Card 2
│       └── Trust Card 3
├── CTA Section
│   ├── Gradient Background
│   ├── Title (serif)
│   ├── Description
│   └── CTA Button (black)
└── Footer
```

## Components and Interfaces

### 1. Header/Navigation

**Purpose**: Navegación sticky con branding institucional

**Visual Design**:
- Background: `bg-white/80 backdrop-blur`
- Border: `border-b border-slate-200`
- Position: `sticky top-0 z-40`
- Logo: Square with slate-900 background, white "A" in serif
- Links: slate-700 text with hover underline
- CTA: "Empieza ahora" (black button with ArrowRight icon)

**Layout**:
```erb
<header class="sticky top-0 z-40 border-b border-slate-200 bg-white/80 backdrop-blur">
  <div class="mx-auto flex max-w-7xl items-center justify-between px-4 py-3 md:px-6">
    <!-- Logo -->
    <!-- Navigation Links -->
    <!-- CTA Button -->
  </div>
</header>
```

**Responsive Behavior**:
- Mobile: Hide navigation links, show only logo and CTA
- Desktop: Show full navigation with links

### 2. Hero Section

**Purpose**: Presentación principal con contenido institucional y momento de IA

**Visual Design**:
- Background: `bg-white`
- Layout: Two-column grid (`md:grid-cols-2`)
- Spacing: `py-24` with `gap-16`
- Max width: `max-w-7xl`

**Left Column (Editorial)**:
- Pill badge: slate border, slate-50 background
- Title: Serif font, 4xl/5xl size, slate-900 color
- Subtitle with italic serif accent
- Body text: slate-600, leading-relaxed
- Two CTA buttons: Primary "Empieza ahora" (black, links to sign up) and Secondary "Ingresa" (outline, links to sign in)
- Feature list with CheckCircle icons

**Right Column (AI Insight Panel)**:
- Component: `components/ai/insight_panel`
- Border: thin slate-200
- Shadow: `shadow-[0_20px_60px_-20px_rgba(134,39,229,0.35)]`
- Glow spot: Purple blur background (ONLY glow on page)
- Content: AI suggestions list
- Action: Purple button with Sparkles icon

**Animation**:
- Editorial content: fade-up on load
- AI panel: fade-up with slight delay

### 3. Features Section

**Purpose**: Mostrar capacidades institucionales en grid

**Visual Design**:
- Background: `bg-white`
- Spacing: `py-16`
- Header: Centered, serif title, slate-600 subtitle
- Grid: 3 columns on desktop, 1 on mobile

**Feature Card Design**:
- Border: `border border-slate-200`
- Background: `bg-white`
- Padding: `p-6`
- Shadow: `shadow-sm`
- Border radius: `rounded-xl`
- Icon container: slate-200/60 background, slate-700 icon
- Title: serif, lg size, semibold
- Description: slate-600, sm size, leading-relaxed

**Features to Display**:
1. **Sílabos estandarizados** (BookOpen icon)
   - "Formatos institucionales, KPIs pedagógicos y versiones comparables"
2. **Calidad educativa** (GraduationCap icon)
   - "Competencias, evidencias, rúbricas y verificación por semestre"
3. **Unidades didácticas** (LayoutTemplate icon)
   - "Estructura clara por semanas con resultados y actividades alineadas"

**Animation**:
- Each card: fade-up on viewport entry

### 4. Workflow Section

**Purpose**: Explicar el proceso institucional con ejemplo de IA

**Visual Design**:
- Background: `bg-slate-50`
- Border: `border-y border-slate-200`
- Layout: Two-column grid
- Spacing: `py-16`

**Left Column (Process)**:
- Title: serif, 2xl/3xl size
- Numbered list: 4 steps
- Each step: Bold title + description
- Text: slate-700 with slate-900 emphasis

**Steps**:
1. Contexto institucional - Planes, programas, políticas
2. Generación supervisada - IA sugiere y tú controlas
3. Revisión y auditoría - Versiones, firmas y trazas
4. Reportes - Calidad, cumplimiento y mejora continua

**Right Column (AI Example)**:
- Card: white background, slate-200 border, shadow-sm
- Content: Example AI suggestions
- Button: Purple with Sparkles icon
- Shadow: `shadow-[0_8px_28px_-6px_rgba(134,39,229,0.45)]`

### 5. Trust Section

**Purpose**: Proyectar confianza institucional

**Visual Design**:
- Background: `bg-white`
- Spacing: `py-16`
- Header: Centered, serif title
- Grid: 3 columns on desktop

**Trust Card Design**:
- Same styling as feature cards
- Icons: ShieldCheck, Building2, FileCheck2
- Slate-colored icons

**Trust Pillars**:
1. **Cumplimiento**
   - "Políticas académicas, firma responsable y trazabilidad"
2. **Gobernanza**
   - "Roles, permisos, versionamiento y auditoría"
3. **Acreditación**
   - "Reportes de evidencia y calidad para procesos externos"

**Animation**:
- Each card: fade-up on viewport entry

### 6. CTA Section

**Purpose**: Llamado a la acción final

**Visual Design**:
- Background: `bg-gradient-to-br from-white to-slate-50`
- Border: `border border-slate-200`
- Border radius: `rounded-2xl`
- Padding: `p-8 md:p-10`
- Layout: 3-column grid (2 cols text, 1 col button)

**Content**:
- Title: serif, 2xl/3xl size
- Description: slate-600, max-w-xl
- Button: "Empieza ahora" (Black with ArrowRight icon, links to sign up)

### 7. Footer

**Purpose**: Información institucional y navegación secundaria

**Visual Design**:
- Background: `bg-white`
- Border: `border-t border-slate-200`
- Layout: Flex row with space-between
- Text: slate-600, sm size

**Content**:
- Logo with "Aurora16 · Neo-Academia Institucional"
- Navigation links: Features, Flujo, Confianza, Demo

## Data Models

### Page Content Structure

```ruby
# Content will be primarily static ERB with i18n support
# No complex data models needed for landing page

# Localization keys structure:
landing:
  hero:
    badge: "Solución académica para universidades e institutos"
    title: "Excelencia académica"
    title_accent: "con asistencia inteligente"
    subtitle: "Planifica, revisa y estandariza sílabos..."
    cta_primary: "Empieza ahora"
    cta_secondary: "Ver funciones"
    features:
      - "Control y estandarización"
      - "Calidad y acreditación"
      - "IA responsable y supervisada"

  ai_insights:
    title: "Insight académico generado"
    items:
      - "Alinear competencia transversal con evidencia..."
      - "Añadir rúbrica breve a la evidencia 3..."
      - "Recalibrar carga horaria en Semana 6..."
    action: "Aplicar optimización"

  features:
    title: "Capacidades institucionales"
    subtitle: "Estandarización curricular, calidad educativa..."
    items:
      syllabus:
        title: "Sílabos estandarizados"
        description: "Formatos institucionales, KPIs..."
      quality:
        title: "Calidad educativa"
        description: "Competencias, evidencias, rúbricas..."
      units:
        title: "Unidades didácticas"
        description: "Estructura clara por semanas..."

  # ... more sections
```

### Icon Mapping

```ruby
# Icon components from Lucide (via Heroicons or inline SVG)
ICONS = {
  brain: "M9.663 17h4.673M12 3v1m6.364...",
  sparkles: "M5 3v4M3 5h4M6 17v4m-2-2h4...",
  arrow_right: "M13 7l5 5m0 0l-5 5m5-5H6",
  shield_check: "M9 12l2 2 4-4m5.618-4.016A11.955...",
  check_circle: "M9 12l2 2 4-4m6 2a9 9 0 11-18 0...",
  book_open: "M12 6.253v13m0-13C10.832 5.477...",
  graduation_cap: "M12 14l9-5-9-5-9 5 9 5z...",
  building: "M19 21V5a2 2 0 00-2-2H7a2 2 0...",
  file_check: "M9 12h6m-6 4h6m2 5H7a2 2 0 01-2-2..."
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

### 6. Why Two-Column Hero Layout?

**Decision**: Split hero into editorial content (left) and AI panel (right)

**Rationale**: Creates a clear narrative: institutional foundation on the left, AI enhancement on the right. This layout visually communicates the Neo-Academia philosophy of "institutional base + AI accent" and gives the AI panel prominence without dominating the page.

### 7. Why Generous Whitespace?

**Decision**: Use larger spacing values (8, 10, 12) and generous padding

**Rationale**: Whitespace projects confidence and professionalism. Dense layouts feel cluttered and less authoritative. Generous spacing improves readability and creates a premium, institutional feel.

### 8. Why Black Primary Buttons?

**Decision**: Use slate-900 (black) for all primary CTAs except AI actions

**Rationale**: Black conveys authority, seriousness, and institutional credibility. It's a timeless, professional choice that works across all contexts. Purple is reserved for AI-specific actions to maintain its special meaning.
