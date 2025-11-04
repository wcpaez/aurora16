# Design Document

## Overview

Este documento detalla el diseño técnico para transformar el sistema de diseño de Aurora16 hacia el estilo "Neo-Academia Institucional con acento IA". La actualización reposiciona el morado #8627E5 como color exclusivo para elementos de IA, mientras que el negro/graphite se convierte en el color primario que transmite autoridad institucional académica.

El diseño mantiene la estructura existente del sistema (design tokens, helpers, componentes) pero redefine valores, comportamientos y documentación para reflejar la nueva identidad visual.

## Architecture

### Design System Layers

```
┌─────────────────────────────────────────────────────────┐
│  Steering Documentation (.kiro/steering/)               │
│  - Guías, principios, reglas de uso                     │
└─────────────────────────────────────────────────────────┘
                          ↓
┌─────────────────────────────────────────────────────────┐
│  Design Tokens (config/design_tokens.rb)                │
│  - Colores, tipografía, spacing, sombras                │
└─────────────────────────────────────────────────────────┘
                          ↓
┌─────────────────────────────────────────────────────────┐
│  Tailwind Configuration (app/assets/tailwind/)          │
│  - CSS variables, theme customization                   │
└─────────────────────────────────────────────────────────┘
                          ↓
┌─────────────────────────────────────────────────────────┐
│  Helper Methods (app/helpers/design_system_helper.rb)   │
│  - Generadores de clases CSS                            │
└─────────────────────────────────────────────────────────┘
                          ↓
┌─────────────────────────────────────────────────────────┐
│  Components (app/views/components/)                      │
│  - Partials reutilizables                               │
└─────────────────────────────────────────────────────────┘
```

### Color Strategy

**Antes (Magical):**
- Primary: Morado #8627e5 (uso global)
- Secondary: Cyan #06b6d4

**Después (Neo-Academia):**
- Primary: Negro/Graphite (slate-900: #0f172a) - autoridad institucional
- AI Accent: Morado #8627e5 - exclusivo para IA
- Secondary: Slate-600 (#475569) - elementos secundarios
- Neutral: Escala slate completa

## Components and Interfaces

### 1. Design Tokens Structure

**File:** `config/design_tokens.rb`

```ruby
class DesignTokens
  COLORS = {
    # Primary: Negro institucional
    primary: {
      50: '#f8fafc',   # slate-50
      100: '#f1f5f9',  # slate-100
      # ... escala completa slate
      900: '#0f172a',  # slate-900 (PRIMARY)
      950: '#020617'   # slate-950
    },

    # AI Accent: Morado exclusivo para IA
    ai: {
      50: '#faf5ff',
      100: '#f3e8ff',
      200: '#e9d5ff',
      300: '#d8b4fe',
      400: '#c084fc',
      500: '#8627e5',  # AI PRIMARY
      600: '#7421c7',
      700: '#6b21a8',
      800: '#581c87',
      900: '#3b0764'
    },

    # Neutral: Base institucional
    neutral: {
      # Escala slate completa
    },

    # Semantic colors (sin cambios)
    success: { ... },
    warning: { ... },
    error: { ... }
  }

  TYPOGRAPHY = {
    families: {
      serif: ['Merriweather', 'Georgia', 'serif'],      # Títulos institucionales
      sans: ['Inter', 'system-ui', 'sans-serif'],       # UI y cuerpo
      mono: ['JetBrains Mono', 'Fira Code', 'monospace']
    },
    # ... sizes, weights
  }

  SHADOWS = {
    # Flat 2.0: sombras suaves
    sm: '0 1px 2px 0 rgb(0 0 0 / 0.05)',
    default: '0 1px 3px 0 rgb(0 0 0 / 0.1)',
    md: '0 4px 6px -1px rgb(0 0 0 / 0.1)',
    lg: '0 10px 15px -3px rgb(0 0 0 / 0.1)',

    # AI-specific: glow suave controlado
    ai_glow: '0 0 20px rgb(134 39 229 / 0.15)',
    ai_glow_strong: '0 20px 60px -20px rgb(134 39 229 / 0.35)'
  }

  EFFECTS = {
    ai_blur: 'blur(60px)',  # Para spot glow de fondo
    border_width: '1px',     # Bordes finos
  }
end
```

### 2. Tailwind CSS Configuration

**File:** `app/assets/tailwind/application.css`

```css
@import "tailwindcss";

@theme {
  /* Colors */
  --color-primary-*: /* slate scale */;
  --color-ai-*: /* purple scale for AI */;
  --color-neutral-*: /* slate scale */;

  /* Typography */
  --font-serif: Merriweather, Georgia, serif;
  --font-sans: Inter, system-ui, sans-serif;
  --font-mono: 'JetBrains Mono', 'Fira Code', monospace;

  /* Shadows - Flat 2.0 */
  --shadow-sm: 0 1px 2px 0 rgb(0 0 0 / 0.05);
  --shadow: 0 1px 3px 0 rgb(0 0 0 / 0.1);
  --shadow-md: 0 4px 6px -1px rgb(0 0 0 / 0.1);
  --shadow-lg: 0 10px 15px -3px rgb(0 0 0 / 0.1);
  --shadow-ai-glow: 0 0 20px rgb(134 39 229 / 0.15);
  --shadow-ai-glow-strong: 0 20px 60px -20px rgb(134 39 229 / 0.35);

  /* Animations */
  --animate-fade-up: fade-up 0.45s cubic-bezier(0.22, 1, 0.36, 1);
}

/* Custom animations */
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

/* Utility classes */
.animate-fade-up {
  animation: fade-up 0.45s cubic-bezier(0.22, 1, 0.36, 1);
}

/* AI-specific utilities */
.ai-glow-spot {
  position: relative;
}

.ai-glow-spot::before {
  content: '';
  position: absolute;
  top: -40px;
  right: -40px;
  width: 160px;
  height: 160px;
  background: rgb(134 39 229 / 0.18);
  border-radius: 50%;
  filter: blur(60px);
  pointer-events: none;
}

/* Reduced motion support */
@media (prefers-reduced-motion: reduce) {
  .animate-fade-up {
    animation: none;
  }
}
```

### 3. Helper Methods Updates

**File:** `app/helpers/design_system_helper.rb`

```ruby
module DesignSystemHelper
  # Button classes generator
  def button_classes(variant: :primary, size: :md, full_width: false)
    base = "inline-flex items-center justify-center gap-2 font-semibold transition-colors focus:outline-none focus:ring-2 focus:ring-offset-2"

    variant_classes = case variant
    when :primary
      # NUEVO: Negro institucional
      "bg-slate-900 text-white hover:bg-slate-800 focus:ring-slate-900 shadow-md"
    when :ai
      # NUEVO: Morado exclusivo para IA
      "bg-[#8627e5] text-white hover:bg-[#7421c7] focus:ring-[#D0B6FF] shadow-[0_10px_30px_-8px_rgba(134,39,229,0.65)]"
    when :secondary
      # Actualizado: slate en lugar de cyan
      "bg-slate-600 text-white hover:bg-slate-700 focus:ring-slate-600 shadow-md"
    when :outline
      "border border-slate-300 bg-white text-slate-800 hover:bg-slate-50 focus:ring-slate-900"
    when :ghost
      "text-slate-700 hover:bg-slate-100 focus:ring-slate-900"
    # ... semantic variants sin cambios
    end

    size_classes = case size
    when :xs then "px-3 py-1.5 text-xs rounded-md"
    when :sm then "px-4 py-2 text-sm rounded-md"
    when :md then "px-5 py-2.5 text-sm rounded-lg"
    when :lg then "px-6 py-3 text-base rounded-lg"
    when :xl then "px-8 py-4 text-lg rounded-xl"
    end

    width_class = full_width ? "w-full" : ""

    [base, variant_classes, size_classes, width_class].join(" ")
  end

  # NUEVO: AI component classes
  def ai_insight_panel_classes
    "relative rounded-2xl border border-slate-200 bg-white p-6 shadow-[0_20px_60px_-20px_rgba(134,39,229,0.35)]"
  end

  def ai_badge_classes
    "inline-flex items-center gap-1.5 rounded-full border border-[#e9d5ff] bg-[#faf5ff] px-3 py-1 text-xs font-medium text-[#8627e5]"
  end

  def ai_glow_spot_classes
    "pointer-events-none absolute -top-10 -right-10 h-40 w-40 rounded-full bg-[#8627e5]/18 blur-3xl"
  end

  # Card classes - actualizado para estilo institucional
  def card_classes(variant: :default, padding: :md, shadow: :md, border: true)
    base = "rounded-xl bg-white"

    border_class = border ? "border border-slate-200" : ""

    shadow_class = case shadow
    when :none then ""
    when :sm then "shadow-sm"
    when :md then "shadow-md"
    when :lg then "shadow-lg"
    end

    padding_class = case padding
    when :none then ""
    when :sm then "p-4"
    when :md then "p-6"
    when :lg then "p-8"
    when :xl then "p-10"
    end

    [base, border_class, shadow_class, padding_class].join(" ")
  end

  # Typography helpers
  def heading_classes(level: 1, serif: true)
    font_family = serif ? "font-serif" : "font-sans"

    size_class = case level
    when 1 then "text-4xl md:text-5xl"
    when 2 then "text-3xl md:text-4xl"
    when 3 then "text-2xl md:text-3xl"
    when 4 then "text-xl md:text-2xl"
    when 5 then "text-lg md:text-xl"
    when 6 then "text-base md:text-lg"
    end

    "#{font_family} #{size_class} font-semibold tracking-tight text-slate-900"
  end
end
```

### 4. Component Partials

#### AI Insight Panel Component

**File:** `app/views/components/ai/_insight_panel.html.erb`

```erb
<%#
  AI Insight Panel - Panel institucional con sugerencias de IA

  Parámetros:
  - title: Título del panel (default: "Insight académico generado")
  - items: Array de sugerencias
  - action_text: Texto del botón (default: "Aplicar optimización")
  - action_url: URL del botón
%>

<div class="<%= ai_insight_panel_classes %>">
  <%# Glow spot - máximo 1 por vista %>
  <div class="<%= ai_glow_spot_classes %>"></div>

  <div class="mb-3 flex items-center gap-2 text-sm font-medium text-slate-700">
    <svg class="size-4 text-[#8627e5]" fill="none" viewBox="0 0 24 24" stroke="currentColor">
      <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9.663 17h4.673M12 3v1m6.364 1.636l-.707.707M21 12h-1M4 12H3m3.343-5.657l-.707-.707m2.828 9.9a5 5 0 117.072 0l-.548.547A3.374 3.374 0 0014 18.469V19a2 2 0 11-4 0v-.531c0-.895-.356-1.754-.988-2.386l-.548-.547z" />
    </svg>
    <%= title || "Insight académico generado" %>
  </div>

  <ul class="space-y-3 text-sm">
    <% items.each do |item| %>
      <li class="rounded-xl border border-slate-200 bg-white p-3 text-slate-800">
        <%= item %>
      </li>
    <% end %>
  </ul>

  <% if action_url %>
    <%= link_to action_url, class: button_classes(variant: :ai, size: :md, full_width: true) do %>
      <%= action_text || "Aplicar optimización" %>
      <svg class="size-4" fill="none" viewBox="0 0 24 24" stroke="currentColor">
        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 3v4M3 5h4M6 17v4m-2-2h4m5-16l2.286 6.857L21 12l-5.714 2.143L13 21l-2.286-6.857L5 12l5.714-2.143L13 3z" />
      </svg>
    <% end %>
  <% end %>
</div>
```

#### AI Badge Component

**File:** `app/views/components/ai/_badge.html.erb`

```erb
<%#
  AI Badge - Badge para identificar funcionalidades de IA

  Parámetros:
  - text: Texto del badge
  - icon: Mostrar icono (default: true)
%>

<span class="<%= ai_badge_classes %>">
  <% if local_assigns.fetch(:icon, true) %>
    <svg class="size-3" fill="none" viewBox="0 0 24 24" stroke="currentColor">
      <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 3v4M3 5h4M6 17v4m-2-2h4m5-16l2.286 6.857L21 12l-5.714 2.143L13 21l-2.286-6.857L5 12l5.714-2.143L13 3z" />
    </svg>
  <% end %>
  <%= text %>
</span>
```

#### Pill Component (Institucional)

**File:** `app/views/components/_pill.html.erb`

```erb
<%#
  Pill - Etiqueta institucional sobria

  Parámetros:
  - text: Texto del pill
%>

<span class="inline-flex items-center gap-2 rounded-full border border-slate-300 bg-slate-50 px-3 py-1 text-xs text-slate-700">
  <%= text %>
</span>
```

## Data Models

No se requieren cambios en modelos de datos. Esta actualización es puramente visual y de configuración.

## Error Handling

### Design Token Access

```ruby
# En caso de que se solicite un color que no existe
def get_color(category, shade)
  DesignTokens::COLORS.dig(category, shade) || DesignTokens::COLORS[:neutral][500]
rescue
  '#64748b' # Fallback a slate-500
end
```

### Helper Method Fallbacks

```ruby
# Si se pasa una variante inválida
def button_classes(variant: :primary, **options)
  valid_variants = [:primary, :ai, :secondary, :outline, :ghost, :success, :warning, :error]
  variant = :primary unless valid_variants.include?(variant)
  # ... resto del método
end
```

## Testing Strategy

### Visual Regression Testing

1. **Capturar screenshots** de componentes clave antes de la actualización
2. **Comparar** después de aplicar cambios
3. **Verificar** que:
   - Botones primarios son negros
   - Elementos AI son morados
   - Tipografía usa serif en títulos
   - Sombras son suaves (Flat 2.0)
   - Animaciones son fade-up

### Manual Testing Checklist

- [ ] Botón primario es negro/graphite
- [ ] Botón AI es morado #8627e5
- [ ] Títulos usan tipografía serif
- [ ] UI usa tipografía sans-serif
- [ ] Sombras son suaves y sutiles
- [ ] AI Insight Panel tiene glow controlado (máximo 1 por vista)
- [ ] AI Badges son morado claro
- [ ] Animaciones son fade-up sin bounces
- [ ] Spacing es amplio entre secciones
- [ ] Bordes son finos (1px)
- [ ] No hay efectos neon o brillo agresivo
- [ ] Reduced motion funciona correctamente

### Component Testing

```ruby
# test/helpers/design_system_helper_test.rb
class DesignSystemHelperTest < ActionView::TestCase
  test "button_classes with primary variant returns slate-900" do
    classes = button_classes(variant: :primary)
    assert_includes classes, "bg-slate-900"
  end

  test "button_classes with ai variant returns purple" do
    classes = button_classes(variant: :ai)
    assert_includes classes, "bg-[#8627e5]"
  end

  test "heading_classes with serif true uses font-serif" do
    classes = heading_classes(level: 1, serif: true)
    assert_includes classes, "font-serif"
  end
end
```

## Design Patterns

### Pattern 1: Hero Editorial

```
┌─────────────────────────────────────────────────────────┐
│                                                         │
│  ┌──────────────────┐    ┌──────────────────┐         │
│  │                  │    │                  │         │
│  │  Mensaje         │    │  AI Insight      │         │
│  │  Institucional   │    │  Panel           │         │
│  │                  │    │  (con glow)      │         │
│  │  - Pill          │    │                  │         │
│  │  - Título serif  │    │  • Sugerencia 1  │         │
│  │  - Descripción   │    │  • Sugerencia 2  │         │
│  │  - Botones       │    │  • Sugerencia 3  │         │
│  │    (negro)       │    │                  │         │
│  │                  │    │  [Botón morado]  │         │
│  │                  │    │                  │         │
│  └──────────────────┘    └──────────────────┘         │
│                                                         │
└─────────────────────────────────────────────────────────┘
```

### Pattern 2: Feature Grid Institucional

```
┌─────────────────────────────────────────────────────────┐
│                                                         │
│              Título serif centrado                      │
│              Descripción sans                           │
│                                                         │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐            │
│  │ Icon     │  │ Icon     │  │ Icon     │            │
│  │ Título   │  │ Título   │  │ Título   │            │
│  │ Desc     │  │ Desc     │  │ Desc     │            │
│  └──────────┘  └──────────┘  └──────────┘            │
│                                                         │
│  Bordes finos, sombras suaves, spacing amplio          │
│                                                         │
└─────────────────────────────────────────────────────────┘
```

### Pattern 3: AI Suggestion Flow

```
1. Usuario ve contenido institucional (negro/slate)
2. Sistema detecta oportunidad de mejora
3. Aparece AI Insight Panel (fade-up)
   - Glow spot morado sutil
   - Lista de sugerencias
   - Botón morado "Aplicar"
4. Usuario aplica o descarta
5. Panel desaparece (fade-out)
```

## Implementation Notes

### Migration Strategy

1. **Fase 1**: Actualizar design tokens y Tailwind config
2. **Fase 2**: Actualizar helpers y crear nuevos componentes AI
3. **Fase 3**: Actualizar steering documentation
4. **Fase 4**: Testing visual y ajustes
5. **Fase 5**: Actualizar documentación visual (`/design_system`)

### Backward Compatibility

- Mantener variantes antiguas como aliases temporales
- Deprecar gradualmente `variant: :magical`
- Logging de uso de variantes deprecated

### Performance Considerations

- CSS variables permiten cambios dinámicos sin recompilación
- Glow effects usan `will-change` para optimización
- Animaciones respetan `prefers-reduced-motion`
- Blur effects limitados (máximo 1 por vista)

## Accessibility Compliance

- **Contraste**: Negro sobre blanco cumple WCAG AAA
- **Morado #8627e5**: Cumple WCAG AA sobre blanco
- **Focus rings**: Visibles en todos los componentes
- **Keyboard navigation**: Sin cambios, mantiene soporte completo
- **Screen readers**: Componentes AI incluyen aria-labels apropiados
- **Reduced motion**: Todas las animaciones se deshabilitan con prefers-reduced-motion

## Visual Examples

### Before vs After

**Botón Primario:**
- Antes: `bg-[#8627e5]` (morado)
- Después: `bg-slate-900` (negro institucional)

**Botón AI:**
- Antes: No existía como variante específica
- Después: `bg-[#8627e5]` (morado exclusivo para IA)

**Tipografía Títulos:**
- Antes: `font-heading` (Plus Jakarta Sans)
- Después: `font-serif` (Merriweather)

**Sombras:**
- Antes: Sombras pronunciadas con glow
- Después: Sombras suaves Flat 2.0

**Animaciones:**
- Antes: Múltiples efectos (gradient-shift, magical-pulse, float)
- Después: Fade-up suave, sin bounces
