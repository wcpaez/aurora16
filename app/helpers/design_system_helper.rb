# frozen_string_literal: true

# Aurora16 Design System Helper - Clean & Modern
module DesignSystemHelper
  # Buttons
  # Note: magical parameter kept for backwards compatibility but ignored (design system simplified)
  def button_classes(variant: :primary, size: :md, disabled: false, magical: false)
    base = "inline-flex items-center justify-center font-medium rounded-lg transition-colors focus:outline-none focus:ring-2 focus:ring-offset-2 cursor-pointer"

    variants = {
      primary: "bg-neutral-900 hover:bg-neutral-800 text-white focus:ring-neutral-900",
      secondary: "bg-neutral-100 hover:bg-neutral-200 text-neutral-700 focus:ring-neutral-500",
      outline: "border border-neutral-300 bg-white text-neutral-700 hover:bg-neutral-50 focus:ring-neutral-500",
      ghost: "text-neutral-600 hover:bg-neutral-100 hover:text-neutral-900 focus:ring-neutral-500",
      danger: "bg-error-600 hover:bg-error-700 text-white focus:ring-error-500",
      success: "bg-success-600 hover:bg-success-700 text-white focus:ring-success-500",
      white: "border border-neutral-300 bg-white text-neutral-700 hover:bg-neutral-50 focus:ring-neutral-500",
      ai: "bg-[#8627e5] hover:bg-[#7321cc] text-white focus:ring-[#8627e5]"
    }

    sizes = {
      xs: "px-2.5 py-1.5 text-xs",
      sm: "px-3 py-2 text-sm",
      md: "px-4 py-2.5 text-sm",
      lg: "px-5 py-3 text-base",
      xl: "px-6 py-3.5 text-base"
    }

    disabled_class = disabled ? "opacity-50 cursor-not-allowed pointer-events-none" : ""

    [ base, variants[variant], sizes[size], disabled_class ].compact.join(" ")
  end

  # Cards
  def card_classes(padding: :md, shadow: :sm, interactive: false, border: true)
    base = "bg-white rounded-xl"
    border_class = border ? "border border-neutral-200" : ""

    paddings = { none: "", sm: "p-4", md: "p-6", lg: "p-8" }
    shadows = { none: "", xs: "shadow-xs", sm: "shadow-sm", md: "shadow-md", lg: "shadow-lg" }

    interactive_class = interactive ? "hover:shadow-md hover:border-neutral-300 transition-all cursor-pointer" : ""

    [ base, border_class, paddings[padding], shadows[shadow], interactive_class ].compact.join(" ")
  end

  # Inputs
  def input_classes(state: :default, size: :md)
    base = "block w-full rounded-lg border bg-white transition-colors focus:outline-none focus:ring-2 focus:ring-offset-0"

    states = {
      default: "border-neutral-300 text-neutral-900 placeholder-neutral-400 focus:border-primary-500 focus:ring-primary-500",
      error: "border-error-500 text-neutral-900 placeholder-neutral-400 focus:border-error-500 focus:ring-error-500",
      success: "border-success-500 text-neutral-900 placeholder-neutral-400 focus:border-success-500 focus:ring-success-500"
    }

    sizes = {
      sm: "px-3 py-2 text-sm",
      md: "px-3.5 py-2.5 text-sm",
      lg: "px-4 py-3 text-base"
    }

    [ base, states[state], sizes[size] ].join(" ")
  end

  # Headings
  def heading_classes(level: 1, color: :default, serif: false)
    font_class = serif ? "font-serif font-semibold" : "font-semibold"
    base = "#{font_class} tracking-tight"

    levels = {
      1 => "text-3xl md:text-4xl",
      2 => "text-2xl md:text-3xl",
      3 => "text-xl md:text-2xl",
      4 => "text-lg md:text-xl",
      5 => "text-base md:text-lg",
      6 => "text-sm md:text-base"
    }

    colors = {
      default: "text-neutral-900",
      muted: "text-neutral-600",
      primary: "text-primary-600"
    }

    [ base, levels[level], colors[color] ].join(" ")
  end

  # Text
  def text_classes(size: :base, weight: :normal, color: :default)
    sizes = {
      xs: "text-xs",
      sm: "text-sm",
      base: "text-base",
      lg: "text-lg",
      xl: "text-xl"
    }

    weights = {
      normal: "font-normal",
      medium: "font-medium",
      semibold: "font-semibold",
      bold: "font-bold"
    }

    colors = {
      default: "text-neutral-900",
      muted: "text-neutral-500",
      light: "text-neutral-400",
      primary: "text-primary-600"
    }

    [ sizes[size], weights[weight], colors[color] ].join(" ")
  end

  # Badges
  def badge_classes(variant: :default, size: :md)
    base = "inline-flex items-center font-medium rounded-full"

    variants = {
      default: "bg-neutral-100 text-neutral-700",
      primary: "bg-primary-100 text-primary-700",
      success: "bg-success-100 text-success-700",
      warning: "bg-warning-100 text-warning-700",
      error: "bg-error-100 text-error-700",
      info: "bg-info-100 text-info-700",
      in_person: "bg-blue-100 text-blue-700",
      virtual: "bg-purple-100 text-purple-700",
      hybrid: "bg-green-100 text-green-700"
    }

    sizes = {
      sm: "px-2 py-0.5 text-xs",
      md: "px-2.5 py-1 text-xs",
      lg: "px-3 py-1 text-sm"
    }

    [ base, variants[variant], sizes[size] ].join(" ")
  end

  # Alerts
  def alert_classes(variant: :info)
    base = "p-4 rounded-lg border"

    variants = {
      default: "bg-neutral-50 border-neutral-200 text-neutral-700",
      primary: "bg-primary-50 border-primary-200 text-primary-700",
      info: "bg-info-50 border-info-200 text-info-700",
      success: "bg-success-50 border-success-200 text-success-700",
      warning: "bg-warning-50 border-warning-200 text-warning-700",
      error: "bg-error-50 border-error-200 text-error-700"
    }

    [ base, variants[variant] ].join(" ")
  end

  # Select
  def select_classes(state: :default, size: :md)
    input_classes(state: state, size: size) + " pr-10"
  end

  # Textarea
  def textarea_classes(state: :default, size: :md)
    input_classes(state: state, size: size) + " resize-y min-h-[100px]"
  end

  # Checkbox/Radio
  def checkbox_classes
    "h-4 w-4 rounded border-neutral-300 text-neutral-900 focus:ring-neutral-500"
  end

  def radio_classes
    "h-4 w-4 border-neutral-300 text-neutral-900 focus:ring-neutral-500"
  end

  # Modal
  def modal_classes(size: :md)
    sizes = {
      sm: "max-w-sm",
      md: "max-w-md",
      lg: "max-w-lg",
      xl: "max-w-xl",
      "2xl": "max-w-2xl"
    }

    {
      overlay: "fixed inset-0 z-50 flex items-center justify-center p-4",
      backdrop: "fixed inset-0 bg-neutral-900/50",
      container: "relative bg-white rounded-xl shadow-lg w-full #{sizes[size]} max-h-[90vh] overflow-hidden"
    }
  end

  # Wizard steps
  def wizard_step_classes(step, current_step)
    base = "flex items-center justify-center w-8 h-8 rounded-full text-sm font-medium"

    if step < current_step
      "#{base} bg-neutral-900 text-white"
    elsif step == current_step
      "#{base} bg-neutral-900 text-white ring-2 ring-neutral-300"
    else
      "#{base} bg-neutral-100 text-neutral-400"
    end
  end

  def wizard_step_label_classes(step, current_step)
    if step <= current_step
      "text-sm font-medium text-neutral-900"
    else
      "text-sm text-neutral-400"
    end
  end

  # AI Components
  def ai_insight_panel_classes
    "relative overflow-hidden rounded-2xl border border-slate-200 bg-gradient-to-br from-slate-50 to-white p-6"
  end

  def ai_glow_spot_classes
    "absolute -right-10 -top-10 h-40 w-40 rounded-full bg-[#8627e5]/10 blur-3xl"
  end
end
