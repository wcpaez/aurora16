# Aurora16 Design System

Sistema de diseño limpio y moderno para la aplicación Aurora16.

## Filosofía

Diseño minimalista inspirado en Notion y Linear. Funcional, limpio, con espaciado generoso. Colores neutros con negro como primario.

## Colores

### Primary (Negro/Neutral)
- `neutral-900`: #18181b (principal para botones y acciones)
- `neutral-800`: #27272a (hover)
- `neutral-700`: #3f3f46

### Neutral (Gray)
- `neutral-50` a `neutral-900` para textos, fondos y bordes

### Semantic
- `success`: Verde (#22c55e)
- `warning`: Amarillo (#f59e0b)
- `error`: Rojo (#ef4444)
- `info`: Azul (#3b82f6)

## Tipografía

- **Font**: Inter (sans-serif) para todo
- **Headings**: font-semibold, tracking-tight
- **Body**: text-neutral-600 o text-neutral-500

## Componentes

### Buttons
```erb
<%= button_classes(variant: :primary, size: :md) %>
```
Variantes: `primary`, `secondary`, `outline`, `ghost`, `danger`, `success`

### Cards
```erb
<%= card_classes(padding: :md, shadow: :sm, interactive: true) %>
```

### Inputs
```erb
<%= input_classes(state: :default, size: :md) %>
```

### Badges
```erb
<%= badge_classes(variant: :success, size: :md) %>
```

## Espaciado

- Cards: `p-4` (sm), `p-6` (md), `p-8` (lg)
- Gaps: `gap-4` para grids, `gap-2` para elementos inline
- Margins entre secciones: `mb-6` a `mb-10`

## Sombras

- `shadow-xs`: Mínima elevación
- `shadow-sm`: Cards normales
- `shadow-md`: Cards hover
- `shadow-lg`: Modales y dropdowns

## Bordes

- Color: `border-neutral-200`
- Radius: `rounded-lg` (8px), `rounded-xl` (12px)

## Estados

- Hover en cards: `hover:shadow-md hover:border-neutral-300`
- Focus: `focus:ring-2 focus:ring-primary-500`
- Active/Selected: `bg-primary-50 text-primary-700`

## Reglas

1. Usar siempre los helpers del design system
2. Fondo de página: `bg-neutral-50`
3. Cards siempre con borde: `border border-neutral-200`
4. Textos secundarios: `text-neutral-500`
5. Sin efectos "mágicos", glows ni gradientes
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
