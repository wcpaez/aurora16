# frozen_string_literal: true

# Aurora16 Design System - Design Tokens Configuration
# This file defines all design tokens used throughout the application
class DesignTokens
  # Color palette with semantic naming - Neo-Academia Institucional
  COLORS = {
    # Primary: Negro/Graphite institucional (slate scale)
    primary: {
      50 => "#f8fafc",
      100 => "#f1f5f9",
      200 => "#e2e8f0",
      300 => "#cbd5e1",
      400 => "#94a3b8",
      500 => "#64748b",
      600 => "#475569",
      700 => "#334155",
      800 => "#1e293b",
      900 => "#0f172a", # Base primary color - Negro institucional
      950 => "#020617"
    },
    # AI Accent: Morado exclusivo para IA
    ai: {
      50 => "#faf5ff",
      100 => "#f3e8ff",
      200 => "#e9d5ff",
      300 => "#d8b4fe",
      400 => "#c084fc",
      500 => "#8627e5", # Base AI color - Morado IA
      600 => "#7421c7",
      700 => "#6b21a8",
      800 => "#581c87",
      900 => "#3b0764"
    },
    # Secondary: Slate para elementos secundarios
    secondary: {
      50 => "#f8fafc",
      100 => "#f1f5f9",
      200 => "#e2e8f0",
      300 => "#cbd5e1",
      400 => "#94a3b8",
      500 => "#64748b",
      600 => "#475569", # Base secondary color
      700 => "#334155",
      800 => "#1e293b",
      900 => "#0f172a"
    },
    # Neutral: Base institucional (slate scale)
    neutral: {
      50 => "#f8fafc",
      100 => "#f1f5f9",
      200 => "#e2e8f0",
      300 => "#cbd5e1",
      400 => "#94a3b8",
      500 => "#64748b", # Base neutral color
      600 => "#475569",
      700 => "#334155",
      800 => "#1e293b",
      900 => "#0f172a",
      950 => "#020617"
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

  # Typography configuration - Neo-Academia Institucional
  TYPOGRAPHY = {
    families: {
      serif: [ "Merriweather", "Georgia", "serif" ],      # Títulos institucionales
      sans: [ "Inter", "system-ui", "sans-serif" ],       # UI y cuerpo
      mono: [ "JetBrains Mono", "Fira Code", "monospace" ],
      # Legacy aliases
      primary: [ "Inter", "system-ui", "sans-serif" ],
      heading: [ "Merriweather", "Georgia", "serif" ]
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

  # Shadow definitions - Flat 2.0 style (soft and subtle)
  SHADOWS = {
    sm: "0 1px 2px 0 rgb(0 0 0 / 0.05)",
    default: "0 1px 3px 0 rgb(0 0 0 / 0.1)",
    md: "0 4px 6px -1px rgb(0 0 0 / 0.1)",
    lg: "0 10px 15px -3px rgb(0 0 0 / 0.1)",
    xl: "0 20px 25px -5px rgb(0 0 0 / 0.1)",
    # AI-specific shadows (controlled glow)
    ai_glow: "0 0 20px rgb(134 39 229 / 0.15)",
    ai_glow_strong: "0 20px 60px -20px rgb(134 39 229 / 0.35)",
    # Legacy shadows (deprecated)
    glow_primary: "0 0 20px rgb(134 39 229 / 0.3)",
    glow_secondary: "0 0 20px rgb(6 182 212 / 0.3)",
    glow_success: "0 0 20px rgb(16 185 129 / 0.3)",
    magical: "0 0 30px rgb(134 39 229 / 0.4), 0 0 60px rgb(6 182 212 / 0.2)"
  }.freeze

  # AI-specific effects
  EFFECTS = {
    ai_blur: "blur(60px)", # Para spot glow de fondo
    border_width: "1px"    # Bordes finos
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
    # Color access methods
    def color(palette, shade = 500)
      COLORS.dig(palette, shade)
    end

    def primary_color(shade = 500)
      color(:primary, shade)
    end

    def secondary_color(shade = 500)
      color(:secondary, shade)
    end

    def neutral_color(shade = 500)
      color(:neutral, shade)
    end

    def semantic_color(type, shade = 500)
      color(type, shade)
    end

    def ai_color(shade = 500)
      color(:ai, shade)
    end

    # Typography access methods
    def font_size(size)
      TYPOGRAPHY[:sizes][size]
    end

    def font_weight(weight)
      TYPOGRAPHY[:weights][weight]
    end

    def font_family(type)
      TYPOGRAPHY[:families][type]&.join(", ")
    end

    def line_height(size)
      TYPOGRAPHY[:line_heights][size]
    end

    # Spacing access methods
    def spacing(size)
      SPACING[size]
    end

    def margin(size)
      spacing(size)
    end

    def padding(size)
      spacing(size)
    end

    # Border and shadow access methods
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

    def effect(type)
      EFFECTS[type]
    end

    # Utility methods for component generation
    def button_colors(variant)
      case variant
      when :primary
        {
          bg: primary_color(900),  # Negro institucional
          hover: primary_color(800),
          text: "#ffffff",
          ring: primary_color(900)
        }
      when :ai
        {
          bg: ai_color(500),  # Morado IA
          hover: ai_color(600),
          text: "#ffffff",
          ring: ai_color(300)
        }
      when :secondary
        {
          bg: secondary_color(600),
          hover: secondary_color(700),
          text: "#ffffff",
          ring: secondary_color(600)
        }
      when :success
        {
          bg: semantic_color(:success, 500),
          hover: semantic_color(:success, 600),
          text: "#ffffff",
          ring: semantic_color(:success, 500)
        }
      else
        button_colors(:primary)
      end
    end

    def input_colors(state)
      case state
      when :success
        {
          border: semantic_color(:success, 300),
          bg: semantic_color(:success, 50),
          text: semantic_color(:success, 900),
          placeholder: semantic_color(:success, 400),
          focus_border: semantic_color(:success, 500),
          focus_ring: semantic_color(:success, 500)
        }
      when :warning
        {
          border: semantic_color(:warning, 300),
          bg: semantic_color(:warning, 50),
          text: semantic_color(:warning, 900),
          placeholder: semantic_color(:warning, 400),
          focus_border: semantic_color(:warning, 500),
          focus_ring: semantic_color(:warning, 500)
        }
      when :error
        {
          border: semantic_color(:error, 300),
          bg: semantic_color(:error, 50),
          text: semantic_color(:error, 900),
          placeholder: semantic_color(:error, 400),
          focus_border: semantic_color(:error, 500),
          focus_ring: semantic_color(:error, 500)
        }
      else
        {
          border: neutral_color(300),
          bg: "#ffffff",
          text: neutral_color(900),
          placeholder: neutral_color(500),
          focus_border: primary_color(500),
          focus_ring: primary_color(500)
        }
      end
    end

    # Generate TailwindCSS class names
    def tailwind_color_class(palette, shade, property = "bg")
      "#{property}-#{palette}-#{shade}"
    end

    def tailwind_spacing_class(size, property = "p")
      "#{property}-#{size}"
    end

    def tailwind_text_class(size)
      "text-#{size}"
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

      TYPOGRAPHY[:sizes].each do |size, value|
        properties << "--font-size-#{size}: #{value};"
      end

      TYPOGRAPHY[:weights].each do |weight, value|
        properties << "--font-weight-#{weight}: #{value};"
      end

      # Spacing
      SPACING.each do |size, value|
        properties << "--spacing-#{size}: #{value};"
      end

      # Border radius
      BORDER_RADIUS.each do |size, value|
        properties << "--border-radius-#{size}: #{value};"
      end

      # Shadows
      SHADOWS.each do |type, value|
        properties << "--shadow-#{type}: #{value};"
      end

      # Gradients
      GRADIENTS.each do |type, value|
        properties << "--gradient-#{type}: #{value};"
      end

      properties.join("\n")
    end

    # Get all available options for a token type
    def available_colors
      COLORS.keys
    end

    def available_color_shades(palette)
      COLORS[palette]&.keys || []
    end

    def available_font_sizes
      TYPOGRAPHY[:sizes].keys
    end

    def available_font_weights
      TYPOGRAPHY[:weights].keys
    end

    def available_spacing_sizes
      SPACING.keys
    end

    def available_border_radius_sizes
      BORDER_RADIUS.keys
    end

    def available_shadows
      SHADOWS.keys
    end

    def available_gradients
      GRADIENTS.keys
    end

    # Validate color contrast for accessibility
    def validate_contrast(foreground, background)
      # This would implement WCAG contrast ratio calculation
      # For now, return true as placeholder
      true
    end

    # Generate component-specific token sets
    def component_tokens(component_type)
      case component_type
      when :button
        {
          variants: [ :primary, :ai, :secondary, :outline, :ghost, :success, :warning, :error, :magical ],
          sizes: [ :xs, :sm, :md, :lg, :xl ],
          states: [ :default, :hover, :focus, :disabled ]
        }
      when :input
        {
          states: [ :default, :success, :warning, :error ],
          sizes: [ :sm, :md, :lg ],
          types: [ :text, :email, :password, :textarea, :select ]
        }
      when :card
        {
          variants: [ :default, :primary, :secondary, :success, :warning, :error, :magical ],
          layouts: [ :default, :horizontal, :vertical, :feature, :content ],
          padding: [ :none, :sm, :md, :lg, :xl ],
          shadows: [ :none, :sm, :md, :lg, :xl ]
        }
      else
        {}
      end
    end
  end
end
