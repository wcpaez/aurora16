# Aurora16 Design System

Sistema de diseño limpio y moderno para la aplicación Aurora16 - Neo-Academia Institucional.

## Filosofía

Diseño minimalista inspirado en Notion y Linear. Funcional, limpio, con espaciado generoso. Colores institucionales con negro como primario y morado exclusivo para IA.

## Colores

### Primary (Negro/Graphite Institucional - Slate Scale)
- `primary-50` a `primary-950`: Escala slate (#f8fafc a #020617)
- `primary-900`: #0f172a (Negro institucional - base)

### AI Accent (Morado exclusivo para IA)
- `ai-50` a `ai-900`: Escala morado (#faf5ff a #3b0764)
- `ai-500`: #8627e5 (Morado IA - base)

### Secondary (Slate para elementos secundarios)
- `secondary-50` a `secondary-900`: Escala slate
- `secondary-600`: #475569 (base)

### Neutral (Base institucional - Slate Scale)
- `neutral-50` a `neutral-950`: Escala slate (#f8fafc a #020617)
- `neutral-500`: #64748b (base)

### Semantic
- `success`: Verde (#10b981)
- `warning`: Amarillo (#f59e0b)
- `error`: Rojo (#ef4444)
- `info`: Cyan (#06b6d4)

## Tipografía

- **Serif**: Merriweather (títulos institucionales)
- **Sans**: Inter (UI y cuerpo)
- **Mono**: JetBrains Mono, Fira Code
- **Headings**: font-semibold, tracking-tight, Merriweather
- **Body**: text-neutral-600 o text-neutral-500, Inter

## Componentes

### Buttons
```erb
<%= button_classes(variant: :primary, size: :md) %>
```
Variantes: `primary`, `ai`, `secondary`, `outline`, `ghost`, `success`, `warning`, `error`, `magical`

### Cards
```erb
<%= card_classes(padding: :md, shadow: :sm, interactive: true) %>
```
Variantes: `default`, `primary`, `secondary`, `success`, `warning`, `error`, `magical`

### Inputs
```erb
<%= input_classes(state: :default, size: :md) %>
```
Estados: `default`, `success`, `warning`, `error`

### Badges
```erb
<%= badge_classes(variant: :success, size: :md) %>
```

## Espaciado (8px grid system)

- Cards: `p-4` (sm), `p-6` (md), `p-8` (lg)
- Gaps: `gap-4` para grids, `gap-2` para elementos inline
- Margins entre secciones: `mb-6` a `mb-10`

## Sombras (Flat 2.0 style - soft and subtle)

- `shadow-sm`: Mínima elevación
- `shadow-md`: Cards normales
- `shadow-lg`: Cards hover
- `shadow-xl`: Modales y dropdowns
- `ai-glow`: Glow controlado para elementos IA
- `ai-glow-strong`: Glow fuerte para elementos IA

## Bordes

- Color: `border-neutral-200`
- Radius: `rounded-lg` (8px), `rounded-xl` (12px), `rounded-2xl` (16px)
- Width: 1px (fino)

## Estados

- Hover en cards: `hover:shadow-md hover:border-neutral-300`
- Focus: `focus:ring-2 focus:ring-primary-500`
- Active/Selected: `bg-primary-50 text-primary-700`

## Efectos AI

- AI Blur: `blur(60px)` para spot glow de fondo
- AI Glow: Sombras controladas con morado

## Gradientes

- `aurora`: linear-gradient(135deg, #8627e5 0%, #06b6d4 100%)
- `cosmic`: linear-gradient(135deg, #8627e5 0%, #4c1d95 50%, #000000 100%)
- `learning`: linear-gradient(135deg, #10b981 0%, #06b6d4 100%)
- `magical`: linear-gradient(135deg, #8627e5 0%, #c084fc 50%, #06b6d4 100%)

## Animaciones

- Fast: 150ms
- Normal: 300ms
- Slow: 500ms

## Reglas

1. Usar siempre los helpers del design system
2. Fondo de página: `bg-neutral-50`
3. Cards siempre con borde: `border border-neutral-200`
4. Textos secundarios: `text-neutral-500`
5. Morado exclusivo para elementos IA
6. Animaciones sutiles: `transition-colors`, `animate-fade-in`

## Rutas del Design System

Documentación visual disponible en:
- `/design-system` - Overview
- `/design-system/buttons` - Botones
- `/design-system/inputs` - Inputs
- `/design-system/cards` - Cards
- `/design-system/modals` - Modales
- `/design-system/typography` - Tipografía
- `/design-system/components` - Componentes
