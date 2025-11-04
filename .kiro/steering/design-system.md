# Aurora16 Design System

Neo-Academia Institucional design system for Aurora16 application, built with Tailwind CSS and custom design tokens.

## Design Philosophy

Aurora16's design system follows the **Neo-Academia Institucional** philosophy: a sober, institutional academic foundation with strategic AI accents. The system projects authority and precision through a black/graphite primary palette, serif typography for editorial content, and generous whitespace. Purple (#8627E5) is reserved exclusively for AI-powered features, creating a clear visual distinction between institutional content and intelligent assistance.

**Core Principles:**
- **Institutional Authority**: Black/graphite as primary color conveys academic seriousness and institutional credibility
- **AI Distinction**: Purple is used only for AI features (insights, suggestions, automated actions) to create clear visual hierarchy
- **Editorial Elegance**: Serif typography (Merriweather) for titles and headings establishes academic gravitas
- **Flat 2.0 Aesthetics**: Soft shadows, thin borders, and subtle effects replace aggressive glows and neon
- **Purposeful Animation**: Smooth fade-up transitions without bounces; animations serve function, not decoration
- **Generous Spacing**: Ample whitespace between sections creates breathing room and professional polish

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
  - `_modal.html.erb`, `_badge.html.erb`, `_pill.html.erb`
  - `ai/_insight_panel.html.erb`, `ai/_badge.html.erb` (AI-specific components)

## Color Palette

### Primary Colors (Institutional)
- **Primary (Black/Graphite)**: Slate-900 `#0f172a`
  - Full slate scale: 50, 100, 200, 300, 400, 500, 600, 700, 800, 900, 950
  - Usage: Primary buttons, main CTAs, institutional actions, navigation
  - Conveys: Authority, seriousness, academic credibility

- **Secondary (Slate)**: Slate-600 `#475569`
  - Usage: Secondary buttons, supporting elements, less prominent actions
  - Conveys: Professional hierarchy, supporting content

### AI Accent Color (Exclusive)
- **AI Purple**: `#8627e5`
  - Full purple scale: 50 (#faf5ff), 100, 200, 300, 400, 500 (#8627e5), 600, 700, 800, 900
  - **CRITICAL**: Use ONLY for AI-powered features:
    - AI insight panels and suggestions
    - AI-generated content indicators
    - AI action buttons (e.g., "Apply AI optimization")
    - AI badges and labels
  - **DO NOT USE** for general primary actions, navigation, or non-AI features
  - Conveys: Intelligence, automation, AI assistance

### Neutral Colors (Institutional Base)
- **Neutral (Slate)**: Complete slate scale
  - Shades: 50 (#f8fafc), 100, 200, 300, 400, 500, 600, 700, 800, 900, 950 (#020617)
  - Usage: Text, backgrounds, borders, cards, dividers
  - Provides: Professional, institutional foundation

### Semantic Colors
- **Success**: `#10b981` - Confirmations, success states
- **Warning**: `#f59e0b` - Warnings, cautions
- **Error**: `#ef4444` - Errors, failed validations
- **Info**: `#06b6d4` - Information, tips

## Typography

### Font Families
- **Serif (Merriweather)**: Titles, headings, editorial content
  - Usage: H1-H6 headings, hero titles, section headers
  - Conveys: Academic authority, institutional gravitas, editorial quality
  - Implementation: `font-serif` or `heading_classes(serif: true)`

- **Sans-Serif (Inter)**: UI elements, body text, interface
  - Usage: Paragraphs, buttons, forms, navigation, cards
  - Conveys: Modern clarity, readability, professional UI
  - Implementation: `font-sans` (default for most UI)

- **Mono (JetBrains Mono, Fira Code)**: Code, technical data
  - Usage: Code blocks, technical specifications, data tables
  - Implementation: `font-mono`

### Font Sizes
- xs: 12px, sm: 14px, base: 16px, lg: 18px, xl: 20px
- 2xl: 24px, 3xl: 30px, 4xl: 36px, 5xl: 48px

### Font Weights
- light: 300, normal: 400, medium: 500, semibold: 600, bold: 700

### Typography Guidelines
- **Titles and Headings**: Always use serif (Merriweather) for institutional authority
- **Body and UI**: Always use sans-serif (Inter) for clarity and readability
- **Hierarchy**: Establish clear visual hierarchy through size and weight, not color
- **Line Height**: Generous line-height (1.6-1.8) for body text improves readability

## Visual Effects (Flat 2.0)

### Shadows (Soft and Subtle)
- **sm**: `0 1px 2px 0 rgb(0 0 0 / 0.05)` - Minimal elevation
- **default**: `0 1px 3px 0 rgb(0 0 0 / 0.1)` - Standard cards
- **md**: `0 4px 6px -1px rgb(0 0 0 / 0.1)` - Elevated cards
- **lg**: `0 10px 15px -3px rgb(0 0 0 / 0.1)` - Modals, popovers
- **AI Glow**: `0 0 20px rgb(134 39 229 / 0.15)` - Subtle AI indicator
- **AI Glow Strong**: `0 20px 60px -20px rgb(134 39 229 / 0.35)` - AI insight panels

### Borders
- **Width**: 1px (thin borders throughout)
- **Colors**: slate-200 for light borders, slate-300 for emphasized borders
- **Radius**: Generous rounded corners (lg: 8px, xl: 12px, 2xl: 16px)

### AI-Specific Effects (Use Sparingly)
- **AI Glow Spot**: Blurred purple circle background effect
  - Implementation: `ai_glow_spot_classes` helper
  - **LIMIT**: Maximum 1 glow spot per view
  - Usage: Behind AI insight panels only

- **AI Blur**: `blur(60px)` for glow spot backgrounds
  - Creates soft, diffused purple ambiance
  - Never use for content or interactive elements

### Animations (Purposeful Only)
- **fade-up**: `0.45s cubic-bezier(0.22, 1, 0.36, 1)`
  - Smooth entrance animation without bounce
  - Usage: Cards, panels, modals appearing
  - Implementation: `animate-fade-up` class

- **Durations**: fast (150ms), normal (300ms), slow (500ms)
- **Reduced Motion**: All animations disabled with `prefers-reduced-motion`

## Components

### Buttons
**Variants**:
- `primary` - **Institutional black** (slate-900) - Main CTAs, primary actions
- `ai` - **AI purple** (#8627e5) - AI-powered actions ONLY (e.g., "Apply AI suggestion")
- `secondary` - Slate-600 - Supporting actions
- `outline` - Border without fill - Tertiary actions
- `ghost` - No border, subtle hover - Minimal actions
- `success`, `warning`, `error` - Semantic states
- `white`, `black` - Monochromatic variants (legacy)

**Sizes**: xs, sm, md, lg, xl

**Usage**:
```erb
<%# Institutional primary button (black) %>
<%= button_tag "Save Changes", class: button_classes(variant: :primary, size: :md) %>

<%# AI-powered action button (purple) %>
<%= button_tag "Apply AI Optimization", class: button_classes(variant: :ai, size: :md) %>

<%# Secondary action %>
<%= button_tag "Cancel", class: button_classes(variant: :secondary, size: :md) %>
```

**Critical Rules**:
- Use `variant: :primary` (black) for all standard primary actions
- Use `variant: :ai` (purple) ONLY for AI-powered features
- Never use purple for non-AI actions

### Cards
**Variants**: default, primary, secondary, success, warning, error

**Layouts**: default, horizontal, vertical, feature, content

**Padding**: none, sm, md, lg, xl

**Shadow**: none, sm, md, lg, xl (soft Flat 2.0 shadows)

**Border**: Thin borders (1px) with slate-200

**Usage**:
```erb
<%# Standard institutional card %>
<div class="<%= card_classes(variant: :default, padding: :lg, shadow: :md, border: true) %>">
  <h3 class="<%= heading_classes(level: 3, serif: true) %>">Card Title</h3>
  <p class="text-slate-600">Card content with generous spacing</p>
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

## AI Components

### AI Insight Panel
Specialized panel for displaying AI-generated insights and suggestions with controlled purple glow.

**Features**:
- Thin border with soft shadow
- Purple glow spot background (maximum 1 per view)
- List of AI suggestions
- Purple AI action button

**Usage**:
```erb
<%= render "components/ai/insight_panel",
    title: "AI Academic Insight",
    items: [
      "Suggestion 1: Optimize curriculum structure",
      "Suggestion 2: Add interdisciplinary connections",
      "Suggestion 3: Enhance assessment criteria"
    ],
    action_text: "Apply AI Optimization",
    action_url: apply_ai_path %>
```

**Critical Rules**:
- Maximum 1 glow spot per view (performance and visual clarity)
- Only use for AI-generated content
- Always include clear AI indicator (icon or badge)

### AI Badge
Small badge to identify AI-powered features or AI-generated content.

**Features**:
- Light purple background (#faf5ff)
- Purple text (#8627e5)
- Optional sparkle icon
- Compact size

**Usage**:
```erb
<%= render "components/ai/badge", text: "AI Generated", icon: true %>
```

### Pill Component
Institutional tags and labels with sober styling.

**Features**:
- Slate background and border
- Compact, rounded design
- No glow or special effects

**Usage**:
```erb
<%= render "components/pill", text: "Academic Program" %>
```

## Design Patterns

### Pattern 1: Hero Editorial
Two-column layout with institutional message on left and AI insight panel on right.

**Structure**:
```
┌─────────────────────────────────────────────┐
│  [Pill: Category]                           │
│                                             │
│  Institutional Title (Serif)                │
│  ┌──────────────┐    ┌──────────────┐     │
│  │              │    │ AI Insight   │     │
│  │ Editorial    │    │ Panel        │     │
│  │ Content      │    │ (with glow)  │     │
│  │              │    │              │     │
│  │ [Black CTA]  │    │ [Purple CTA] │     │
│  └──────────────┘    └──────────────┘     │
└─────────────────────────────────────────────┘
```

**Usage**:
- Left: Institutional content with serif titles, black buttons
- Right: AI suggestions with purple accent
- Generous spacing between columns
- Maximum 1 glow spot (on AI panel)

### Pattern 2: AI Suggestion Flow
Progressive disclosure of AI insights.

**Flow**:
1. User views institutional content (black/slate palette)
2. System detects optimization opportunity
3. AI Insight Panel appears with fade-up animation
4. User reviews suggestions
5. User clicks purple "Apply" button or dismisses
6. Panel fades out

### Pattern 3: Feature Grid Institucional
Grid of feature cards with consistent institutional styling.

**Structure**:
- Serif title centered at top
- Grid of cards with thin borders and soft shadows
- Icons in slate colors
- Generous spacing between cards
- No purple unless feature is AI-powered

## Visual Identity Rules

### What to DO
✓ Use black/graphite (slate-900) for primary actions and institutional elements
✓ Use serif typography (Merriweather) for titles and headings
✓ Use purple (#8627e5) exclusively for AI features
✓ Apply soft shadows (Flat 2.0 style)
✓ Use thin borders (1px)
✓ Provide generous whitespace between sections
✓ Use fade-up animations sparingly
✓ Limit glow effects to maximum 1 per view
✓ Maintain clear visual hierarchy through typography and spacing

### What NOT to DO
✗ Never use purple for non-AI primary actions
✗ Never use neon effects or aggressive glows
✗ Never saturate the interface with animations
✗ Never use gradients for backgrounds (solid colors only)
✗ Never use sans-serif for main titles (use serif)
✗ Never use multiple glow spots on same view
✗ Never use purple for navigation or standard buttons
✗ Never compromise contrast for aesthetics (WCAG AA minimum)

### Color Usage Guidelines
- **Black/Slate**: 80% of interface (institutional foundation)
- **Purple**: 5-10% of interface (AI features only)
- **White/Light Slate**: Backgrounds and spacing
- **Semantic Colors**: Error, success, warning states only

## Spacing System

8px grid-based spacing system with emphasis on generous whitespace:
- 0: 0px, 1: 4px, 2: 8px, 3: 12px, 4: 16px
- 5: 20px, 6: 24px, 8: 32px, 10: 40px
- 12: 48px, 16: 64px, 20: 80px, 24: 96px, 32: 128px

**Neo-Academia Guidelines**:
- Use larger spacing values (8, 10, 12) between sections for breathing room
- Maintain consistent spacing within components
- Generous padding in cards and panels (lg: 24px, xl: 40px)

## Border Radius

- none: 0px, sm: 2px, default: 4px, md: 6px
- lg: 8px, xl: 12px, 2xl: 16px, 3xl: 24px, full: 9999px

**Neo-Academia Guidelines**:
- Prefer larger radius values (lg, xl, 2xl) for modern, soft appearance
- Cards typically use xl (12px) or 2xl (16px)
- Buttons use lg (8px) or xl (12px)

## Shadows (Flat 2.0)

**Standard Shadows** (soft and subtle):
- **sm**: `0 1px 2px 0 rgb(0 0 0 / 0.05)` - Minimal elevation
- **default**: `0 1px 3px 0 rgb(0 0 0 / 0.1)` - Standard cards
- **md**: `0 4px 6px -1px rgb(0 0 0 / 0.1)` - Elevated cards
- **lg**: `0 10px 15px -3px rgb(0 0 0 / 0.1)` - Modals, popovers

**AI-Specific Shadows**:
- **ai_glow**: `0 0 20px rgb(134 39 229 / 0.15)` - Subtle AI indicator
- **ai_glow_strong**: `0 20px 60px -20px rgb(134 39 229 / 0.35)` - AI insight panels only

**Guidelines**:
- Use soft shadows throughout (Flat 2.0 style)
- AI glow shadows only for AI components
- Never combine multiple shadow types on same element

## Accessibility

- **Contrast**: All colors meet WCAG AA standards minimum
  - Black (slate-900) on white: AAA compliance
  - Purple (#8627e5) on white: AA compliance
  - Always test color combinations for sufficient contrast
- **Focus States**: Visible focus rings on all interactive components
  - Primary actions: slate-900 focus ring
  - AI actions: purple focus ring with light purple offset
- **Reduced Motion**: Respects `prefers-reduced-motion` by disabling all animations
  - fade-up animations automatically disabled
  - No motion for users who prefer reduced motion
- **Screen Readers**: `.sr-only` classes for screen reader-only content
  - AI components include descriptive aria-labels
  - All interactive elements have accessible names
- **Keyboard Navigation**: All components are keyboard navigable
  - Tab order follows logical flow
  - Enter/Space activate buttons and controls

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

### General Guidelines
1. **Use helpers**: Always use `button_classes()`, `card_classes()`, `heading_classes()`, etc. instead of writing classes manually
2. **Consistency**: Keep variants and sizes consistent throughout the application
3. **Responsive**: All components are responsive by default
4. **Accessibility**: Always include labels, aria-labels, and focus states
5. **Design Tokens**: Use tokens from `DesignTokens` class for programmatic values
6. **Reusable components**: Use partials in `app/views/components/` instead of duplicating code

### Neo-Academia Specific Guidelines

#### Color Usage
- **Primary actions**: Always use `variant: :primary` (black) for standard CTAs
- **AI actions**: Only use `variant: :ai` (purple) for AI-powered features
- **Never mix**: Don't use purple for non-AI elements or black for AI elements
- **Semantic colors**: Use success/warning/error only for their intended states

#### Typography
- **Titles and headings**: Always use `heading_classes(serif: true)` or `font-serif`
- **UI and body text**: Use `font-sans` (Inter) for clarity
- **Hierarchy**: Establish through size and weight, not color
- **Line height**: Use generous line-height (1.6-1.8) for readability

#### Visual Effects
- **Shadows**: Use soft Flat 2.0 shadows throughout
- **Borders**: Thin borders (1px) with slate-200 or slate-300
- **Animations**: Use fade-up sparingly; avoid animation overload
- **Glow effects**: Maximum 1 AI glow spot per view
- **Spacing**: Generous whitespace between sections (use spacing scale 8+)

#### AI Components
- **Clear indicators**: Always mark AI features with badges or labels
- **Glow limitation**: Never use more than 1 glow spot per view
- **Purple exclusivity**: Reserve purple exclusively for AI features
- **Contextual placement**: Place AI panels adjacent to related content

#### Code Examples

**Correct Usage**:
```erb
<%# Institutional button (black) %>
<%= button_tag "Save", class: button_classes(variant: :primary) %>

<%# AI button (purple) %>
<%= button_tag "Apply AI", class: button_classes(variant: :ai) %>

<%# Serif heading %>
<h1 class="<%= heading_classes(level: 1, serif: true) %>">
  Academic Title
</h1>

<%# AI insight panel with glow %>
<%= render "components/ai/insight_panel",
    title: "AI Suggestions",
    items: @ai_suggestions,
    action_url: apply_path %>
```

**Incorrect Usage**:
```erb
<%# DON'T: Purple for non-AI action %>
<%= button_tag "Save", class: button_classes(variant: :ai) %>

<%# DON'T: Sans-serif for main title %>
<h1 class="<%= heading_classes(level: 1, serif: false) %>">
  Main Title
</h1>

<%# DON'T: Multiple glow spots %>
<%= render "components/ai/insight_panel" %>
<%= render "components/ai/insight_panel" %> <!-- Second glow! -->
```

### Migration from Magical Style
If updating existing code from the old "Magical" style:
1. Replace `variant: :primary` purple buttons with black (no code change needed, just token update)
2. Add `variant: :ai` for AI-specific actions
3. Update headings to use `serif: true`
4. Remove gradient backgrounds and aggressive glows
5. Replace magical animations with fade-up
6. Update shadows to Flat 2.0 style
