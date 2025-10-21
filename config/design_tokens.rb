# frozen_string_literal: true

# Aurora16 Design System - Design Tokens Configuration
# This file defines all design tokens used throughout the application
class DesignTokens
  # Color palette with semantic naming
  COLORS = {
    primary: {
      50 => "#faf5ff",
      100 => "#f3e8ff",
      200 => "#e9d5ff",
      300 => "#d8b4fe",
      400 => "#c084fc",
      500 => "#8627e5", # Base primary color
      600 => "#7c3aed",
      700 => "#6b21a8",
      800 => "#581c87",
      900 => "#4c1d95"
    },
    secondary: {
      50 => "#ecfeff",
      100 => "#cffafe",
      200 => "#a5f3fc",
      300 => "#67e8f9",
      400 => "#22d3ee",
      500 => "#06b6d4", # Base secondary color
      600 => "#0891b2",
      700 => "#0e7490",
      800 => "#155e75",
      900 => "#164e63"
    },
    neutral: {
      50 => "#ffffff",
      100 => "#f5f5f5",
      200 => "#e5e5e5",
      300 => "#d4d4d4",
      400 => "#a3a3a3",
      500 => "#737373", # Base neutral color
      600 => "#525252",
      700 => "#404040",
      800 => "#262626",
      900 => "#171717",
      950 => "#000000"
    },
    success: {
      50 => "#ecfdf5",
      500 => "#10b981",
      600 => "#059669"
    },
    warning: {
      50 => "#fffbeb",
      500 => "#f59e0b",
      600 => "#d97706"
    },
    error: {
      50 => "#fef2f2",
      500 => "#ef4444",
      600 => "#dc2626"
    },
    info: {
      50 => "#ecfeff",
      500 => "#06b6d4",
      600 => "#0891b2"
    }
  }.freeze

  # Typography configuration
  TYPOGRAPHY = {
    families: {
      primary: [ "Inter", "system-ui", "sans-serif" ],
      heading: [ "Plus Jakarta Sans", "system-ui", "sans-serif" ],
      mono: [ "JetBrains Mono", "Fira Code", "monospace" ]
    },
    sizes: {
      xs: "0.75rem",    # 12px
      sm: "0.875rem",   # 14px
      base: "1rem",     # 16px
      lg: "1.125rem",   # 18px
      xl: "1.25rem",    # 20px
      '2xl': "1.5rem",  # 24px
      '3xl': "1.875rem", # 30px
      '4xl': "2.25rem", # 36px
      '5xl': "3rem"     # 48px
    },
    weights: {
      light: 300,
      normal: 400,
      medium: 500,
      semibold: 600,
      bold: 700
    },
    line_heights: {
      xs: "1rem",
      sm: "1.25rem",
      base: "1.5rem",
      lg: "1.75rem",
      xl: "1.75rem",
      '2xl': "2rem",
      '3xl': "2.25rem",
      '4xl': "2.5rem",
      '5xl': "1"
    }
  }.freeze

  # Spacing scale (8px grid system)
  SPACING = {
    0 => "0px",
    1 => "0.25rem",  # 4px
    2 => "0.5rem",   # 8px
    3 => "0.75rem",  # 12px
    4 => "1rem",     # 16px
    5 => "1.25rem",  # 20px
    6 => "1.5rem",   # 24px
    8 => "2rem",     # 32px
    10 => "2.5rem",  # 40px
    12 => "3rem",    # 48px
    16 => "4rem",    # 64px
    20 => "5rem",    # 80px
    24 => "6rem",    # 96px
    32 => "8rem"     # 128px
  }.freeze

  # Border radius values
  BORDER_RADIUS = {
    none: "0px",
    sm: "0.125rem",   # 2px
    default: "0.25rem", # 4px
    md: "0.375rem",   # 6px
    lg: "0.5rem",     # 8px
    xl: "0.75rem",    # 12px
    '2xl': "1rem",    # 16px
    '3xl': "1.5rem",  # 24px
    full: "9999px"
  }.freeze

  # Shadow definitions
  SHADOWS = {
    sm: "0 1px 2px 0 rgb(0 0 0 / 0.05)",
    default: "0 1px 3px 0 rgb(0 0 0 / 0.1), 0 1px 2px -1px rgb(0 0 0 / 0.1)",
    md: "0 4px 6px -1px rgb(0 0 0 / 0.1), 0 2px 4px -2px rgb(0 0 0 / 0.1)",
    lg: "0 10px 15px -3px rgb(0 0 0 / 0.1), 0 4px 6px -4px rgb(0 0 0 / 0.1)",
    xl: "0 20px 25px -5px rgb(0 0 0 / 0.1), 0 8px 10px -6px rgb(0 0 0 / 0.1)",
    glow_primary: "0 0 20px rgb(134 39 229 / 0.3)",
    glow_secondary: "0 0 20px rgb(6 182 212 / 0.3)",
    glow_success: "0 0 20px rgb(16 185 129 / 0.3)",
    magical: "0 0 30px rgb(134 39 229 / 0.4), 0 0 60px rgb(6 182 212 / 0.2)"
  }.freeze

  # Magical gradients
  GRADIENTS = {
    aurora: "linear-gradient(135deg, #8627e5 0%, #06b6d4 100%)",
    cosmic: "linear-gradient(135deg, #8627e5 0%, #4c1d95 50%, #000000 100%)",
    learning: "linear-gradient(135deg, #10b981 0%, #06b6d4 100%)",
    magical: "linear-gradient(135deg, #8627e5 0%, #c084fc 50%, #06b6d4 100%)"
  }.freeze

  # Animation durations
  ANIMATIONS = {
    fast: "150ms",
    normal: "300ms",
    slow: "500ms"
  }.freeze

  # Helper methods for accessing design tokens
  class << self
    def color(palette, shade = 500)
      COLORS.dig(palette, shade)
    end

    def font_size(size)
      TYPOGRAPHY[:sizes][size]
    end

    def font_weight(weight)
      TYPOGRAPHY[:weights][weight]
    end

    def spacing(size)
      SPACING[size]
    end

    def border_radius(size)
      BORDER_RADIUS[size]
    end

    def shadow(type)
      SHADOWS[type]
    end

    def gradient(type)
      GRADIENTS[type]
    end

    def animation_duration(speed)
      ANIMATIONS[speed]
    end

    # Generate CSS custom properties for use in views
    def css_custom_properties
      properties = []

      # Colors
      COLORS.each do |palette, shades|
        shades.each do |shade, value|
          properties << "--color-#{palette}-#{shade}: #{value};"
        end
      end

      # Typography
      TYPOGRAPHY[:families].each do |name, fonts|
        properties << "--font-family-#{name}: #{fonts.join(', ')};"
      end

      # Spacing
      SPACING.each do |size, value|
        properties << "--spacing-#{size}: #{value};"
      end

      properties.join("\n")
    end

    # Validate color contrast for accessibility
    def validate_contrast(foreground, background)
      # This would implement WCAG contrast ratio calculation
      # For now, return true as placeholder
      true
    end
  end
end
