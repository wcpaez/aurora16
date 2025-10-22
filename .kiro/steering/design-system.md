# Aurora16 Design System

"Magical" and educational design system for Aurora16 application, built with Tailwind CSS and custom design tokens.

## Design Philosophy

Aurora16's design system is crafted to create an engaging and magical educational experience that inspires creativity in teachers. It combines modern visual elements with "magical" effects (gradients, glows, animations) to make the experience more memorable.

## Design System Structure

### Design Tokens
- **Location**: `config/design_tokens.rb`
- **Ruby Class**: `DesignTokens` with helper methods to access tokens
- **CSS Variables**: Defined in `app/assets/tailwind/application.css` using `@theme`

### Helper Methods
- **Location**: `app/helpers/design_system_helper.rb`
- **Purpose**: Generate consistent Tailwind CSS classes for components
- **Main Methods**:
  - `button_classes()` - Buttons with variants
  - `card_classes()` - Cards with layouts
  - `input_classes()` - Inputs with validation states
  - `text_classes()` - Consistent typography
  - `modal_classes()` - Modals with sizes

### Reusable Components
- **Location**: `app/views/components/`
- **Structure**:
  - `buttons/_button.html.erb`
  - `cards/_card.html.erb`, `_feature_card.html.erb`
  - `forms/_input.html.erb`, `_textarea.html.erb`, `_select.html.erb`, `_checkbox.html.erb`, `_radio.html.erb`
  - `_modal.html.erb`, `_badge.html.erb`

## Color Palette

### Primary Colors
- **Primary (Aurora Purple)**: `#8627e5` (500)
  - Shades: 50, 100, 200, 300, 400, 500, 600, 700, 800, 900
  - Usage: Primary actions, CTAs, highlighted elements
  
- **Secondary (Cyan)**: `#06b6d4` (500)
  - Shades: 50, 100, 200, 300, 400, 500, 600, 700, 800, 900
  - Usage: Secondary actions, visual complements

### Neutral Colors
- **Neutral (Grayscale)**: Pure grayscale
  - Shades: 50 (#ffffff), 100, 200, 300, 400, 500, 600, 700, 800, 900, 950 (#000000)
  - Usage: Text, backgrounds, borders

### Semantic Colors
- **Success**: `#10b981` - Confirmations, success states
- **Warning**: `#f59e0b` - Warnings, cautions
- **Error**: `#ef4444` - Errors, failed validations
- **Info**: `#06b6d4` - Information, tips

## Typography

### Font Families
- **Primary (Inter)**: Body text, paragraphs, UI
- **Heading (Plus Jakarta Sans)**: Titles, headings
- **Mono (JetBrains Mono, Fira Code)**: Code, technical data

### Font Sizes
- xs: 12px, sm: 14px, base: 16px, lg: 18px, xl: 20px
- 2xl: 24px, 3xl: 30px, 4xl: 36px, 5xl: 48px

### Font Weights
- light: 300, normal: 400, medium: 500, semibold: 600, bold: 700

## Magical Effects

### Gradients
- **Aurora**: `linear-gradient(135deg, #8627e5 0%, #06b6d4 100%)`
- **Cosmic**: `linear-gradient(135deg, #8627e5 0%, #4c1d95 50%, #000000 100%)`
- **Learning**: `linear-gradient(135deg, #10b981 0%, #06b6d4 100%)`
- **Magical**: `linear-gradient(135deg, #8627e5 0%, #c084fc 50%, #06b6d4 100%)`

### Glow Effects
- **Primary Glow**: `0 0 20px rgb(134 39 229 / 0.3)`
- **Secondary Glow**: `0 0 20px rgb(6 182 212 / 0.3)`
- **Magical Glow**: `0 0 30px rgb(134 39 229 / 0.4), 0 0 60px rgb(6 182 212 / 0.2)`

### Animations
- **gradient-shift**: Gradient animation (3s)
- **magical-pulse**: Magical pulse (2s)
- **float**: Smooth floating (3s) - for AI elements
- **Durations**: fast (150ms), normal (300ms), slow (500ms)

## Components

### Buttons
**Variants**:
- `primary` - Primary action (purple)
- `secondary` - Secondary action (cyan)
- `outline` - Border without fill
- `ghost` - No border, subtle hover
- `success`, `warning`, `error` - Semantic
- `magical` - With aurora gradient and glow
- `white`, `black` - Monochromatic variants
- `white_outline`, `black_outline` - Monochromatic borders

**Sizes**: xs, sm, md, lg, xl

**Usage**:
```erb
<%= button_tag "Click me", class: button_classes(variant: :primary, size: :md) %>
<%= button_tag "Magic!", class: button_classes(variant: :magical, magical: true) %>
```

### Cards
**Variants**: default, primary, secondary, success, warning, error, magical

**Layouts**: default, horizontal, vertical, feature, content

**Padding**: none, sm, md, lg, xl

**Shadow**: none, sm, md, lg, xl

**Usage**:
```erb
<div class="<%= card_classes(variant: :primary, padding: :lg, shadow: :md) %>">
  Content here
</div>
```

### Inputs
**States**: default, success, warning, error

**Sizes**: sm, md, lg

**Usage**:
```erb
<%= render "components/forms/input",
    type: "email",
    name: "email",
    label: "Email",
    placeholder: "your@email.com",
    state: :default %>
```

### Modals
**Sizes**: xs, sm, md, lg, xl, 2xl, 3xl, 4xl, 5xl, 6xl, 7xl, full

**Usage**:
```erb
<%= render "components/modal",
    id: "my-modal",
    title: "Modal Title",
    size: :lg do %>
  Modal content here
<% end %>
```

## Spacing System

8px grid-based spacing system:
- 0: 0px, 1: 4px, 2: 8px, 3: 12px, 4: 16px
- 5: 20px, 6: 24px, 8: 32px, 10: 40px
- 12: 48px, 16: 64px, 20: 80px, 24: 96px, 32: 128px

## Border Radius

- none: 0px, sm: 2px, default: 4px, md: 6px
- lg: 8px, xl: 12px, 2xl: 16px, 3xl: 24px, full: 9999px

## Shadows

- sm, default, md, lg, xl: Standard shadows
- glow_primary, glow_secondary, glow_success: Glow effects
- magical: Combined magical shadow

## Accessibility

- **Contrast**: All colors meet WCAG AA standards
- **Focus States**: Visible focus rings on all interactive components
- **Reduced Motion**: Respects `prefers-reduced-motion` by disabling animations
- **Screen Readers**: `.sr-only` classes for screen reader-only content
- **Keyboard Navigation**: All components are keyboard navigable

## Visual Documentation

Visit `/design_system` in the application to see:
- `/design_system` - Complete overview
- `/design_system/typography` - Typography
- `/design_system/buttons` - Buttons
- `/design_system/inputs` - Inputs and forms
- `/design_system/cards` - Cards
- `/design_system/modals` - Modals
- `/design_system/components` - All components

## Best Practices

1. **Use helpers**: Always use `button_classes()`, `card_classes()`, etc. instead of writing classes manually
2. **Consistency**: Keep variants and sizes consistent throughout the application
3. **Magical effects**: Use sparingly to avoid UI overload
4. **Responsive**: All components are responsive by default
5. **Accessibility**: Always include labels, aria-labels, and focus states
6. **Design Tokens**: Use tokens from `DesignTokens` class for programmatic values
7. **Reusable components**: Use partials in `app/views/components/` instead of duplicating code
