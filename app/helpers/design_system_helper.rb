# frozen_string_literal: true

# Aurora16 Design System Helper
# Provides utility methods for consistent component styling using TailwindCSS classes
module DesignSystemHelper
  # Button component with design system variants
  def button_classes(variant: :primary, size: :md, disabled: false, magical: false, special_action: false)
    base_classes = "inline-flex items-center justify-center font-semibold rounded-lg transition-colors duration-200 focus:outline-none focus:ring-2 focus:ring-offset-2 cursor-pointer"

    variant_classes = {
      primary: "bg-slate-900 hover:bg-slate-800 text-white focus:ring-slate-900 shadow-md",
      ai: "bg-[#8627e5] hover:bg-[#7421c7] text-white focus:ring-[#D0B6FF] shadow-[0_10px_30px_-8px_rgba(134,39,229,0.65)]",
      secondary: "bg-slate-600 hover:bg-slate-700 text-white focus:ring-slate-600 shadow-md",
      outline: "border border-slate-300 bg-white text-slate-800 hover:bg-slate-50 focus:ring-slate-900",
      ghost: "text-slate-700 hover:bg-slate-100 focus:ring-slate-900",
      success: "bg-success-500 hover:bg-success-600 text-white focus:ring-success-500 shadow-md",
      warning: "bg-warning-500 hover:bg-warning-600 text-white focus:ring-warning-500 shadow-md",
      error: "bg-error-500 hover:bg-error-600 text-white focus:ring-error-500 shadow-md",
      magical: "bg-aurora-gradient hover:glow-primary text-white focus:ring-primary-500 magical-focus",
      # Nuevas variantes blancas y negras
      white: "bg-white hover:bg-neutral-50 text-neutral-900 border border-neutral-200 focus:ring-neutral-500",
      white_outline: "border-2 border-white text-white hover:bg-white hover:text-neutral-900 focus:ring-white",
      black: "bg-neutral-900 hover:bg-neutral-800 text-white focus:ring-neutral-500",
      black_outline: "border-2 border-neutral-900 text-neutral-900 hover:bg-neutral-900 hover:text-white focus:ring-neutral-500"
    }

    size_classes = {
      xs: "px-3 py-1.5 text-xs rounded-md",
      sm: "px-4 py-2 text-sm rounded-md",
      md: "px-5 py-2.5 text-sm rounded-lg",
      lg: "px-6 py-3 text-base rounded-lg",
      xl: "px-8 py-4 text-lg rounded-xl"
    }

    disabled_classes = disabled ? "opacity-50 cursor-not-allowed" : ""
    magical_classes = magical ? "animate-magical-pulse glow-primary" : ""
    special_action_classes = special_action ? "special-action-button magical-hover" : ""

    [ base_classes, variant_classes[variant], size_classes[size], disabled_classes, magical_classes, special_action_classes ].compact.join(" ")
  end

  # Card component classes with different layouts and purposes
  def card_classes(variant: :default, padding: :md, shadow: :md, layout: :default, interactive: false, magical: false, border: true)
    base_classes = "bg-white rounded-xl transition-all duration-200"

    border_class = border ? "border border-slate-200" : ""

    padding_classes = {
      none: "",
      sm: "p-4",
      md: "p-6",
      lg: "p-8",
      xl: "p-10"
    }

    shadow_classes = {
      none: "",
      sm: "shadow-sm",
      md: "shadow-md",
      lg: "shadow-lg",
      xl: "shadow-xl"
    }

    variant_classes = {
      default: "",
      primary: "border-slate-300 bg-slate-50",
      secondary: "border-slate-300 bg-slate-50",
      success: "border-success-200 bg-success-50",
      warning: "border-warning-200 bg-warning-50",
      error: "border-error-200 bg-error-50",
      magical: "bg-gradient-to-br from-primary-500 to-secondary-500 border-0 text-white"
    }

    layout_classes = {
      default: "",
      horizontal: "flex flex-row items-center space-x-4",
      vertical: "flex flex-col space-y-4",
      feature: "text-center",
      content: "divide-y divide-slate-200"
    }

    interactive_classes = interactive ? "cursor-pointer hover:shadow-lg hover:-translate-y-1" : ""
    magical_classes = magical ? "hover:shadow-glow-primary animate-pulse" : ""

    [ base_classes, border_class, variant_classes[variant], layout_classes[layout], padding_classes[padding], shadow_classes[shadow], interactive_classes, magical_classes ].compact.join(" ")
  end

  # Input component classes with comprehensive validation states
  def input_classes(state: :default, size: :md, disabled: false)
    base_classes = "block w-full rounded-lg border transition-all duration-200 focus:outline-none focus:ring-2 focus:ring-offset-2"

    size_classes = {
      sm: "px-2.5 py-1.5 text-sm",
      md: "px-3 py-2 text-base",
      lg: "px-4 py-3 text-lg"
    }

    state_classes = {
      default: "border-neutral-300 bg-white text-neutral-900 placeholder-neutral-500 focus:border-primary-500 focus:ring-primary-500",
      success: "border-success-500 bg-success-50 text-success-900 placeholder-success-400 focus:border-success-500 focus:ring-success-500 pr-10",
      warning: "border-warning-500 bg-warning-50 text-warning-900 placeholder-warning-400 focus:border-warning-500 focus:ring-warning-500 pr-10",
      error: "border-error-500 bg-error-50 text-error-900 placeholder-error-400 focus:border-error-500 focus:ring-error-500 pr-10"
    }

    disabled_classes = disabled ? "opacity-50 cursor-not-allowed bg-neutral-100" : ""

    [ base_classes, size_classes[size], state_classes[state], disabled_classes ].compact.join(" ")
  end

  # Textarea component classes with consistent styling
  def textarea_classes(state: :default, size: :md, disabled: false, rows: 3)
    base_classes = "block w-full rounded-lg border transition-all duration-200 focus:outline-none focus:ring-2 focus:ring-offset-2 resize-vertical"

    size_classes = {
      sm: "px-2.5 py-1.5 text-sm",
      md: "px-3 py-2 text-base",
      lg: "px-4 py-3 text-lg"
    }

    state_classes = {
      default: "border-neutral-300 bg-white text-neutral-900 placeholder-neutral-500 focus:border-primary-500 focus:ring-primary-500",
      success: "border-success-500 bg-success-50 text-success-900 placeholder-success-400 focus:border-success-500 focus:ring-success-500",
      warning: "border-warning-500 bg-warning-50 text-warning-900 placeholder-warning-400 focus:border-warning-500 focus:ring-warning-500",
      error: "border-error-500 bg-error-50 text-error-900 placeholder-error-400 focus:border-error-500 focus:ring-error-500"
    }

    disabled_classes = disabled ? "opacity-50 cursor-not-allowed bg-neutral-100" : ""

    [ base_classes, size_classes[size], state_classes[state], disabled_classes ].compact.join(" ")
  end

  # Select component classes with consistent styling
  def select_classes(state: :default, size: :md, disabled: false)
    base_classes = "block w-full rounded-lg border transition-all duration-200 focus:outline-none focus:ring-2 focus:ring-offset-2 bg-white"

    size_classes = {
      sm: "px-2.5 py-1.5 text-sm pr-8",
      md: "px-3 py-2 text-base pr-10",
      lg: "px-4 py-3 text-lg pr-12"
    }

    state_classes = {
      default: "border-neutral-300 text-neutral-900 focus:border-primary-500 focus:ring-primary-500",
      success: "border-success-500 bg-success-50 text-success-900 focus:border-success-500 focus:ring-success-500",
      warning: "border-warning-500 bg-warning-50 text-warning-900 focus:border-warning-500 focus:ring-warning-500",
      error: "border-error-500 bg-error-50 text-error-900 focus:border-error-500 focus:ring-error-500"
    }

    disabled_classes = disabled ? "opacity-50 cursor-not-allowed bg-neutral-100" : ""

    [ base_classes, size_classes[size], state_classes[state], disabled_classes ].compact.join(" ")
  end

  # Checkbox and radio button classes
  def checkbox_classes(state: :default, disabled: false)
    base_classes = "h-4 w-4 rounded border-neutral-300 text-primary-600 focus:ring-primary-500 focus:ring-offset-0 transition-colors duration-200"

    state_classes = {
      default: "",
      success: "border-success-500 text-success-600 focus:ring-success-500",
      warning: "border-warning-500 text-warning-600 focus:ring-warning-500",
      error: "border-error-500 text-error-600 focus:ring-error-500"
    }

    disabled_classes = disabled ? "opacity-50 cursor-not-allowed" : ""

    [ base_classes, state_classes[state], disabled_classes ].compact.join(" ")
  end

  def radio_classes(state: :default, disabled: false)
    base_classes = "h-4 w-4 border-neutral-300 text-primary-600 focus:ring-primary-500 focus:ring-offset-0 transition-colors duration-200"

    state_classes = {
      default: "",
      success: "border-success-500 text-success-600 focus:ring-success-500",
      warning: "border-warning-500 text-warning-600 focus:ring-warning-500",
      error: "border-error-500 text-error-600 focus:ring-error-500"
    }

    disabled_classes = disabled ? "opacity-50 cursor-not-allowed" : ""

    [ base_classes, state_classes[state], disabled_classes ].compact.join(" ")
  end

  # Heading component classes with proper hierarchy and spacing
  def heading_classes(level: 1, variant: :default, color: :default, magical: false, display: false, serif: true)
    # Font family - serif for institutional authority, sans for UI
    font_family = serif ? "font-serif" : "font-sans"
    base_classes = "#{font_family} font-semibold tracking-tight"

    # Heading level styles with proper hierarchy
    level_classes = {
      1 => display ? "text-5xl lg:text-6xl leading-none" : "text-4xl md:text-5xl leading-tight",
      2 => display ? "text-4xl lg:text-5xl leading-none" : "text-3xl md:text-4xl leading-tight",
      3 => display ? "text-3xl lg:text-4xl leading-tight" : "text-2xl md:text-3xl leading-tight",
      4 => "text-xl md:text-2xl leading-tight",
      5 => "text-lg md:text-xl leading-tight",
      6 => "text-base md:text-lg leading-tight"
    }

    # Color variants for headings
    color_classes = {
      default: "text-slate-900",
      muted: "text-slate-700",
      subtle: "text-slate-600",
      primary: "text-slate-900",
      secondary: "text-slate-600",
      success: "text-success-600",
      warning: "text-warning-600",
      error: "text-error-600",
      white: "text-white"
    }

    # Variant styles for different heading purposes
    variant_classes = {
      default: "",
      hero: "text-center",
      section: "border-b border-slate-200 pb-2",
      card: "mb-0"
    }

    # Magical gradient text effect
    magical_classes = magical ? "text-aurora-gradient" : ""

    # Display text gets extra styling
    display_classes = display ? "font-extrabold" : ""

    [ base_classes, level_classes[level], color_classes[color], variant_classes[variant], display_classes, magical_classes ].compact.join(" ")
  end

  # Display text classes for hero sections and large text
  def display_text_classes(size: :xl, weight: :bold, color: :default, magical: false, centered: false)
    base_classes = "font-heading tracking-tight"

    size_classes = {
      sm: "text-3xl lg:text-4xl leading-tight",
      md: "text-4xl lg:text-5xl leading-tight",
      lg: "text-5xl lg:text-6xl leading-none",
      xl: "text-6xl lg:text-7xl leading-none",
      "2xl": "text-7xl lg:text-8xl leading-none"
    }

    weight_classes = {
      semibold: "font-semibold",
      bold: "font-bold",
      extrabold: "font-extrabold",
      black: "font-black"
    }

    color_classes = {
      default: "text-neutral-900",
      muted: "text-neutral-700",
      primary: "text-primary-600",
      secondary: "text-secondary-600",
      white: "text-white"
    }

    alignment_classes = centered ? "text-center" : ""
    magical_classes = magical ? "text-aurora-gradient" : ""

    [ base_classes, size_classes[size], weight_classes[weight], color_classes[color], alignment_classes, magical_classes ].compact.join(" ")
  end

  # Text component classes with design system typography
  def text_classes(variant: :body, size: :base, weight: :normal, color: :default, magical: false)
    size_classes = {
      xs: "text-xs",
      sm: "text-sm",
      base: "text-base",
      lg: "text-lg",
      xl: "text-xl",
      "2xl": "text-2xl",
      "3xl": "text-3xl",
      "4xl": "text-4xl",
      "5xl": "text-5xl"
    }

    weight_classes = {
      light: "font-light",
      normal: "font-normal",
      medium: "font-medium",
      semibold: "font-semibold",
      bold: "font-bold"
    }

    color_classes = {
      default: "text-neutral-900",
      muted: "text-neutral-600",
      subtle: "text-neutral-500",
      primary: "text-primary-600",
      secondary: "text-secondary-600",
      success: "text-success-600",
      warning: "text-warning-600",
      error: "text-error-600",
      white: "text-white"
    }

    variant_classes = {
      body: "font-primary",
      heading: "font-heading",
      mono: "font-mono"
    }

    magical_classes = magical ? "text-aurora-gradient" : ""

    [ variant_classes[variant], size_classes[size], weight_classes[weight], color_classes[color], magical_classes ].compact.join(" ")
  end

  # Paragraph text classes with optimal readability
  def paragraph_classes(size: :base, color: :default, leading: :relaxed, spacing: :normal)
    base_classes = "font-primary"

    size_classes = {
      sm: "text-sm",
      base: "text-base",
      lg: "text-lg",
      xl: "text-xl"
    }

    color_classes = {
      default: "text-neutral-700",
      muted: "text-neutral-600",
      subtle: "text-neutral-500",
      primary: "text-primary-700",
      secondary: "text-secondary-700",
      white: "text-white"
    }

    leading_classes = {
      tight: "leading-tight",
      snug: "leading-snug",
      normal: "leading-normal",
      relaxed: "leading-relaxed",
      loose: "leading-loose"
    }

    spacing_classes = {
      none: "",
      normal: "mb-4",
      large: "mb-6"
    }

    [ base_classes, size_classes[size], color_classes[color], leading_classes[leading], spacing_classes[spacing] ].compact.join(" ")
  end

  # Badge component classes
  def badge_classes(variant: :default, size: :md)
    base_classes = "inline-flex items-center rounded-full font-medium"

    size_classes = {
      sm: "px-2 py-0.5 text-xs",
      md: "px-2.5 py-0.5 text-sm",
      lg: "px-3 py-1 text-base"
    }

    variant_classes = {
      default: "bg-neutral-100 text-neutral-800",
      primary: "bg-primary-100 text-primary-800",
      secondary: "bg-secondary-100 text-secondary-800",
      success: "bg-success-100 text-success-800",
      warning: "bg-warning-100 text-warning-800",
      error: "bg-error-100 text-error-800",
      magical: "bg-aurora-gradient text-white glow-primary"
    }

    [ base_classes, size_classes[size], variant_classes[variant] ].compact.join(" ")
  end

  # Alert component classes
  def alert_classes(variant: :info)
    base_classes = "p-4 rounded-lg border"

    variant_classes = {
      info: "bg-info-50 border-info-200 text-info-800",
      success: "bg-success-50 border-success-200 text-success-800",
      warning: "bg-warning-50 border-warning-200 text-warning-800",
      error: "bg-error-50 border-error-200 text-error-800",
      magical: "bg-magical-gradient border-0 text-white glow-magical"
    }

    [ base_classes, variant_classes[variant] ].compact.join(" ")
  end

  # Text color utility classes
  def text_color_classes(color: :default, shade: 600)
    color_classes = {
      default: "text-neutral-#{shade}",
      primary: "text-primary-#{shade}",
      secondary: "text-secondary-#{shade}",
      neutral: "text-neutral-#{shade}",
      success: "text-success-#{shade}",
      warning: "text-warning-#{shade}",
      error: "text-error-#{shade}",
      info: "text-info-#{shade}",
      white: "text-white",
      black: "text-black"
    }

    color_classes[color] || color_classes[:default]
  end

  # Text size utility classes
  def text_size_classes(size: :base)
    size_classes = {
      xs: "text-xs",
      sm: "text-sm",
      base: "text-base",
      lg: "text-lg",
      xl: "text-xl",
      "2xl": "text-2xl",
      "3xl": "text-3xl",
      "4xl": "text-4xl",
      "5xl": "text-5xl",
      "6xl": "text-6xl",
      "7xl": "text-7xl",
      "8xl": "text-8xl",
      "9xl": "text-9xl"
    }

    size_classes[size] || size_classes[:base]
  end

  # Text weight utility classes
  def text_weight_classes(weight: :normal)
    weight_classes = {
      thin: "font-thin",
      extralight: "font-extralight",
      light: "font-light",
      normal: "font-normal",
      medium: "font-medium",
      semibold: "font-semibold",
      bold: "font-bold",
      extrabold: "font-extrabold",
      black: "font-black"
    }

    weight_classes[weight] || weight_classes[:normal]
  end

  # Text alignment utility classes
  def text_align_classes(align: :left)
    align_classes = {
      left: "text-left",
      center: "text-center",
      right: "text-right",
      justify: "text-justify"
    }

    align_classes[align] || align_classes[:left]
  end

  # Text decoration utility classes
  def text_decoration_classes(decoration: :none)
    decoration_classes = {
      none: "no-underline",
      underline: "underline",
      overline: "overline",
      line_through: "line-through"
    }

    decoration_classes[decoration] || decoration_classes[:none]
  end

  # Text transform utility classes
  def text_transform_classes(transform: :none)
    transform_classes = {
      none: "normal-case",
      uppercase: "uppercase",
      lowercase: "lowercase",
      capitalize: "capitalize"
    }

    transform_classes[transform] || transform_classes[:none]
  end

  # Line height utility classes
  def line_height_classes(leading: :normal)
    leading_classes = {
      none: "leading-none",
      tight: "leading-tight",
      snug: "leading-snug",
      normal: "leading-normal",
      relaxed: "leading-relaxed",
      loose: "leading-loose"
    }

    leading_classes[leading] || leading_classes[:normal]
  end

  # Letter spacing utility classes
  def letter_spacing_classes(tracking: :normal)
    tracking_classes = {
      tighter: "tracking-tighter",
      tight: "tracking-tight",
      normal: "tracking-normal",
      wide: "tracking-wide",
      wider: "tracking-wider",
      widest: "tracking-widest"
    }

    tracking_classes[tracking] || tracking_classes[:normal]
  end

  # Generate magical gradient background
  def magical_gradient(type: :aurora)
    gradients = {
      aurora: "bg-aurora-gradient",
      cosmic: "bg-cosmic-gradient",
      learning: "bg-learning-gradient",
      magical: "bg-magical-gradient"
    }

    gradients[type] || gradients[:aurora]
  end

  # Generate glow effect classes
  def glow_effect(color: :primary, hover: false)
    effects = {
      primary: hover ? "hover-glow-primary" : "glow-primary",
      secondary: hover ? "hover-glow-secondary" : "glow-secondary",
      success: hover ? "hover-glow-success" : "glow-success",
      magical: "glow-magical"
    }

    effects[color] || effects[:primary]
  end

  # Modal component classes with size variants and accessibility features
  def modal_classes(size: :md, backdrop: true)
    base_classes = "fixed inset-0 z-50 flex items-center justify-center p-4"

    size_classes = {
      xs: "max-w-xs",
      sm: "max-w-sm",
      md: "max-w-md",
      lg: "max-w-lg",
      xl: "max-w-xl",
      "2xl": "max-w-2xl",
      "3xl": "max-w-3xl",
      "4xl": "max-w-4xl",
      "5xl": "max-w-5xl",
      "6xl": "max-w-6xl",
      "7xl": "max-w-7xl",
      full: "max-w-full w-full h-full"
    }

    # Responsive container classes based on size
    responsive_classes = case size
    when :xs, :sm
      "max-w-[90vw] sm:max-w-sm"
    when :md
      "max-w-[90vw] sm:max-w-md"
    when :lg
      "max-w-[90vw] sm:max-w-lg"
    when :xl
      "max-w-[90vw] sm:max-w-xl"
    when :"2xl"
      "max-w-[95vw] sm:max-w-2xl"
    when :"3xl"
      "max-w-[95vw] sm:max-w-3xl"
    when :"4xl", :"5xl", :"6xl", :"7xl"
      "max-w-[98vw] sm:#{size_classes[size]}"
    when :full
      "max-w-full w-full h-full"
    else
      "max-w-[90vw] sm:max-w-md"
    end

    container_base = "relative bg-white rounded-xl shadow-xl border border-neutral-200 w-full overflow-hidden"
    container_height = size == :full ? "h-full" : "max-h-[90vh]"

    container_classes = [ container_base, responsive_classes, container_height ].join(" ")

    {
      overlay: base_classes,
      backdrop: backdrop ? "fixed inset-0 bg-neutral-900/50 backdrop-blur-sm" : "",
      container: container_classes
    }
  end

  # Modal header classes
  def modal_header_classes
    "flex items-center justify-between p-6 border-b border-neutral-200"
  end

  # Modal body classes
  def modal_body_classes(scrollable: true)
    base_classes = "p-6"
    scrollable_classes = scrollable ? "overflow-y-auto max-h-[60vh]" : ""

    [ base_classes, scrollable_classes ].compact.join(" ")
  end

  # Modal footer classes
  def modal_footer_classes
    "flex items-center justify-end gap-3 p-6 border-t border-neutral-200 bg-neutral-50"
  end

  # Modal close button classes
  def modal_close_classes
    "text-neutral-400 hover:text-neutral-600 focus:outline-none focus:ring-2 focus:ring-primary-500 focus:ring-offset-2 rounded-lg p-1 transition-colors duration-200"
  end

  # AI Insight Panel classes - for AI-generated insights and suggestions
  def ai_insight_panel_classes
    "relative rounded-2xl border border-slate-200 bg-white p-6 shadow-[0_20px_60px_-20px_rgba(134,39,229,0.35)]"
  end

  # AI Badge classes - for identifying AI-powered features
  def ai_badge_classes
    "inline-flex items-center gap-1.5 rounded-full border border-[#e9d5ff] bg-[#faf5ff] px-3 py-1 text-xs font-medium text-[#8627e5]"
  end

  # AI Glow Spot classes - for background glow effect (maximum 1 per view)
  def ai_glow_spot_classes
    "pointer-events-none absolute -top-10 -right-10 h-40 w-40 rounded-full bg-[#8627e5]/18 blur-3xl"
  end

  # Wizard step circle classes - for numbered step indicators in wizard flows
  # Returns appropriate styling based on step state (completed, current, upcoming)
  def wizard_step_circle_classes(step, current_step)
    base_classes = "flex items-center justify-center w-8 h-8 rounded-full text-sm font-semibold transition-colors duration-200"

    if step < current_step
      # Completed step - filled with checkmark styling
      "#{base_classes} bg-slate-900 text-white"
    elsif step == current_step
      # Current step - highlighted with ring
      "#{base_classes} bg-slate-900 text-white ring-2 ring-slate-900 ring-offset-2"
    else
      # Upcoming step - muted appearance
      "#{base_classes} bg-slate-100 text-slate-400 border border-slate-200"
    end
  end

  # Wizard step label classes - for step text labels in wizard flows
  # Returns appropriate styling based on step state (completed, current, upcoming)
  def wizard_step_label_classes(step, current_step)
    base_classes = "text-sm font-medium transition-colors duration-200"

    if step < current_step
      # Completed step - normal text
      "#{base_classes} text-slate-700"
    elsif step == current_step
      # Current step - emphasized
      "#{base_classes} text-slate-900 font-semibold"
    else
      # Upcoming step - muted
      "#{base_classes} text-slate-400"
    end
  end

  # Wizard step connector classes - for the vertical line between steps
  def wizard_step_connector_classes(step, current_step)
    base_classes = "ml-4 w-0.5 h-8 transition-colors duration-200"

    if step < current_step
      # Completed connector - filled
      "#{base_classes} bg-slate-900"
    else
      # Upcoming connector - muted
      "#{base_classes} bg-slate-200"
    end
  end
end
