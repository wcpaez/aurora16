# Aurora16 Design System - Design Document

## Overview

The Aurora16 Design System creates a cohesive, modern, and magical visual language for an educational Rails application with AI elements. The system leverages TailwindCSS for implementation while maintaining semantic naming conventions and accessibility standards. The design balances professional educational aesthetics with subtle magical elements that evoke innovation and intelligence.

## Architecture

### Design Token Structure
```
Design Tokens
├── Colors
│   ├── Brand (Primary/Secondary)
│   ├── Semantic (Success/Warning/Error/Info)
│   ├── Neutral (Grays)
│   └── Magical (Gradients/Special)
├── Typography
│   ├── Font Families
│   ├── Font Sizes
│   ├── Font Weights
│   └── Line Heights
├── Spacing
│   ├── Margins
│   ├── Padding
│   └── Gaps
└── Effects
    ├── Shadows
    ├── Borders
    └── Animations
```

### Component Hierarchy
```
Components
├── Atoms
│   ├── Buttons
│   ├── Inputs
│   ├── Icons
│   └── Typography
├── Molecules
│   ├── Form Groups
│   ├── Navigation Items
│   └── Card Headers
└── Organisms
    ├── Cards
    ├── Modals
    ├── Navigation
    └── Forms
```

## Components and Interfaces

### Color Palette

#### Primary Colors (Aurora Purple)
Your chosen purple #8627e5 represents creativity, intelligence, and magical AI capabilities.

```css
/* Primary - Aurora Purple */
primary-50: #faf5ff    /* Very light purple */
primary-100: #f3e8ff   /* Light purple */
primary-200: #e9d5ff   /* Lighter purple */
primary-300: #d8b4fe   /* Light medium purple */
primary-400: #c084fc   /* Medium purple */
primary-500: #8627e5   /* Base primary - Your chosen color */
primary-600: #7c3aed   /* Dark purple */
primary-700: #6b21a8   /* Darker purple */
primary-800: #581c87   /* Very dark purple */
primary-900: #4c1d95   /* Darkest purple */
```

#### Secondary Colors (Complementary Cyan)
Complementary cyan-blue that pairs beautifully with purple, representing innovation and clarity.

```css
/* Secondary - Complementary Cyan */
secondary-50: #ecfeff   /* Very light cyan */
secondary-100: #cffafe  /* Light cyan */
secondary-200: #a5f3fc  /* Lighter cyan */
secondary-300: #67e8f9  /* Light medium cyan */
secondary-400: #22d3ee  /* Medium cyan */
secondary-500: #06b6d4  /* Base secondary */
secondary-600: #0891b2  /* Dark cyan */
secondary-700: #0e7490  /* Darker cyan */
secondary-800: #155e75  /* Very dark cyan */
secondary-900: #164e63  /* Darkest cyan */
```

#### Neutral Colors (Pure Grayscale)
Clean grayscale from pure white to pure black for maximum versatility and contrast.

```css
/* Neutral - Pure Grayscale */
neutral-50: #ffffff    /* Pure white */
neutral-100: #f5f5f5   /* Very light gray */
neutral-200: #e5e5e5   /* Light gray */
neutral-300: #d4d4d4   /* Light medium gray */
neutral-400: #a3a3a3   /* Medium gray */
neutral-500: #737373   /* Base neutral */
neutral-600: #525252   /* Dark gray */
neutral-700: #404040   /* Darker gray */
neutral-800: #262626   /* Very dark gray */
neutral-900: #171717   /* Almost black */
neutral-950: #000000   /* Pure black */
```

#### Semantic Colors

```css
/* Success - Emerald */
success-50: #ecfdf5
success-500: #10b981
success-600: #059669

/* Warning - Amber */
warning-50: #fffbeb
warning-500: #f59e0b
warning-600: #d97706

/* Error - Red */
error-50: #fef2f2
error-500: #ef4444
error-600: #dc2626

/* Info - Cyan */
info-50: #ecfeff
info-500: #06b6d4
info-600: #0891b2
```

#### Magical Gradients

```css
/* Aurora Gradient - Primary to Secondary */
aurora-gradient: linear-gradient(135deg, #8627e5 0%, #06b6d4 100%)

/* Cosmic Gradient - Deep purple to black */
cosmic-gradient: linear-gradient(135deg, #8627e5 0%, #4c1d95 50%, #000000 100%)

/* Learning Gradient - Success to Secondary */
learning-gradient: linear-gradient(135deg, #10b981 0%, #06b6d4 100%)

/* Magical Glow - Purple to Cyan */
magical-gradient: linear-gradient(135deg, #8627e5 0%, #c084fc 50%, #06b6d4 100%)
```

### Typography

#### Font Families
```css
/* Primary Font - Inter (Modern, readable) */
font-primary: 'Inter', system-ui, -apple-system, sans-serif

/* Heading Font - Plus Jakarta Sans (Friendly, educational) */
font-heading: 'Plus Jakarta Sans', system-ui, -apple-system, sans-serif

/* Code Font - JetBrains Mono (Technical content) */
font-mono: 'JetBrains Mono', 'Fira Code', monospace
```

#### Font Sizes & Line Heights
```css
/* Text Sizes */
text-xs: 0.75rem (12px) / line-height: 1rem
text-sm: 0.875rem (14px) / line-height: 1.25rem
text-base: 1rem (16px) / line-height: 1.5rem
text-lg: 1.125rem (18px) / line-height: 1.75rem
text-xl: 1.25rem (20px) / line-height: 1.75rem
text-2xl: 1.5rem (24px) / line-height: 2rem
text-3xl: 1.875rem (30px) / line-height: 2.25rem
text-4xl: 2.25rem (36px) / line-height: 2.5rem
text-5xl: 3rem (48px) / line-height: 1
```

#### Font Weights
```css
font-light: 300
font-normal: 400
font-medium: 500
font-semibold: 600
font-bold: 700
```

### Spacing System

Following 8px grid system for consistent spacing:

```css
/* Spacing Scale */
space-0: 0px
space-1: 0.25rem (4px)
space-2: 0.5rem (8px)
space-3: 0.75rem (12px)
space-4: 1rem (16px)
space-5: 1.25rem (20px)
space-6: 1.5rem (24px)
space-8: 2rem (32px)
space-10: 2.5rem (40px)
space-12: 3rem (48px)
space-16: 4rem (64px)
space-20: 5rem (80px)
space-24: 6rem (96px)
space-32: 8rem (128px)
```

### Border Radius

```css
/* Border Radius */
rounded-none: 0px
rounded-sm: 0.125rem (2px)
rounded: 0.25rem (4px)
rounded-md: 0.375rem (6px)
rounded-lg: 0.5rem (8px)
rounded-xl: 0.75rem (12px)
rounded-2xl: 1rem (16px)
rounded-3xl: 1.5rem (24px)
rounded-full: 9999px
```

### Shadows & Effects

```css
/* Shadows */
shadow-sm: 0 1px 2px 0 rgb(0 0 0 / 0.05)
shadow: 0 1px 3px 0 rgb(0 0 0 / 0.1), 0 1px 2px -1px rgb(0 0 0 / 0.1)
shadow-md: 0 4px 6px -1px rgb(0 0 0 / 0.1), 0 2px 4px -2px rgb(0 0 0 / 0.1)
shadow-lg: 0 10px 15px -3px rgb(0 0 0 / 0.1), 0 4px 6px -4px rgb(0 0 0 / 0.1)
shadow-xl: 0 20px 25px -5px rgb(0 0 0 / 0.1), 0 8px 10px -6px rgb(0 0 0 / 0.1)

/* Magical Glows */
glow-primary: 0 0 20px rgb(134 39 229 / 0.3)
glow-secondary: 0 0 20px rgb(6 182 212 / 0.3)
glow-success: 0 0 20px rgb(16 185 129 / 0.3)
```

## Data Models

### Design Token Configuration

```ruby
# config/design_tokens.rb
class DesignTokens
  COLORS = {
    primary: {
      50 => '#faf5ff',
      100 => '#f3e8ff',
      200 => '#e9d5ff',
      300 => '#d8b4fe',
      400 => '#c084fc',
      500 => '#8627e5',
      600 => '#7c3aed',
      700 => '#6b21a8',
      800 => '#581c87',
      900 => '#4c1d95'
    },
    secondary: {
      50 => '#ecfeff',
      100 => '#cffafe',
      200 => '#a5f3fc',
      300 => '#67e8f9',
      400 => '#22d3ee',
      500 => '#06b6d4',
      600 => '#0891b2',
      700 => '#0e7490',
      800 => '#155e75',
      900 => '#164e63'
    },
    neutral: {
      50 => '#ffffff',
      100 => '#f5f5f5',
      200 => '#e5e5e5',
      300 => '#d4d4d4',
      400 => '#a3a3a3',
      500 => '#737373',
      600 => '#525252',
      700 => '#404040',
      800 => '#262626',
      900 => '#171717',
      950 => '#000000'
    }
  }.freeze

  TYPOGRAPHY = {
    families: {
      primary: ['Inter', 'system-ui', 'sans-serif'],
      heading: ['Plus Jakarta Sans', 'system-ui', 'sans-serif'],
      mono: ['JetBrains Mono', 'monospace']
    },
    sizes: {
      xs: '0.75rem',
      sm: '0.875rem',
      # ... full scale
    }
  }.freeze

  SPACING = {
    0 => '0px',
    1 => '0.25rem',
    # ... full scale
  }.freeze
end
```

### Component Configuration

```ruby
# app/helpers/design_system_helper.rb
module DesignSystemHelper
  def button_classes(variant: :primary, size: :md, disabled: false)
    base_classes = "inline-flex items-center justify-center font-medium rounded-lg transition-all duration-200 focus:outline-none focus:ring-2 focus:ring-offset-2"

    variant_classes = {
      primary: "bg-primary-500 hover:bg-primary-600 text-white focus:ring-primary-500",
      secondary: "bg-secondary-500 hover:bg-secondary-600 text-white focus:ring-secondary-500",
      outline: "border-2 border-primary-500 text-primary-500 hover:bg-primary-50 focus:ring-primary-500"
    }

    size_classes = {
      sm: "px-3 py-2 text-sm",
      md: "px-4 py-2.5 text-base",
      lg: "px-6 py-3 text-lg"
    }

    disabled_classes = disabled ? "opacity-50 cursor-not-allowed" : ""

    [base_classes, variant_classes[variant], size_classes[size], disabled_classes].join(" ")
  end
end
```

## Error Handling

### Accessibility Compliance
- All components must meet WCAG 2.1 AA standards
- Color contrast ratios: 4.5:1 for normal text, 3:1 for large text
- Keyboard navigation support for all interactive elements
- Screen reader compatibility with proper ARIA labels

### Fallback Strategies
- Graceful degradation for older browsers
- System font fallbacks for web fonts
- Default styling when TailwindCSS fails to load

### Validation Rules
- Color contrast validation in development
- Component prop validation
- Accessibility testing integration

## Testing Strategy

### Visual Regression Testing
- Storybook integration for component documentation
- Chromatic for visual testing
- Cross-browser compatibility testing

### Accessibility Testing
- axe-core integration for automated accessibility testing
- Manual keyboard navigation testing
- Screen reader testing with NVDA/JAWS

### Performance Testing
- CSS bundle size monitoring
- Font loading optimization
- Critical CSS extraction

### Component Testing
- Unit tests for helper methods
- Integration tests for component rendering
- User interaction testing with Capybara

## Implementation Guidelines

### TailwindCSS Configuration
```javascript
// tailwind.config.js
module.exports = {
  content: [
    './app/views/**/*.html.erb',
    './app/helpers/**/*.rb',
    './app/assets/stylesheets/**/*.css',
    './app/javascript/**/*.js'
  ],
  theme: {
    extend: {
      colors: {
        primary: {
          50: '#faf5ff',
          100: '#f3e8ff',
          200: '#e9d5ff',
          300: '#d8b4fe',
          400: '#c084fc',
          500: '#8627e5',
          600: '#7c3aed',
          700: '#6b21a8',
          800: '#581c87',
          900: '#4c1d95'
        },
        secondary: {
          50: '#ecfeff',
          100: '#cffafe',
          200: '#a5f3fc',
          300: '#67e8f9',
          400: '#22d3ee',
          500: '#06b6d4',
          600: '#0891b2',
          700: '#0e7490',
          800: '#155e75',
          900: '#164e63'
        },
        neutral: {
          50: '#ffffff',
          100: '#f5f5f5',
          200: '#e5e5e5',
          300: '#d4d4d4',
          400: '#a3a3a3',
          500: '#737373',
          600: '#525252',
          700: '#404040',
          800: '#262626',
          900: '#171717',
          950: '#000000'
        }
      },
      fontFamily: {
        'primary': ['Inter', 'system-ui', 'sans-serif'],
        'heading': ['Plus Jakarta Sans', 'system-ui', 'sans-serif'],
        'mono': ['JetBrains Mono', 'monospace']
      },
      boxShadow: {
        'glow-primary': '0 0 20px rgb(134 39 229 / 0.3)',
        'glow-secondary': '0 0 20px rgb(6 182 212 / 0.3)'
      }
    }
  },
  plugins: [
    require('@tailwindcss/forms'),
    require('@tailwindcss/typography')
  ]
}
```

### Rails Integration
- Helper methods for consistent component generation
- Partial templates for reusable components
- ViewComponent integration for complex components
- Stimulus controllers for interactive behavior

### Documentation Structure
- Component library with live examples
- Usage guidelines and best practices
- Accessibility requirements for each component
- Code snippets ready for copy-paste implementation
