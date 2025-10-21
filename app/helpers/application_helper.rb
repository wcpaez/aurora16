module ApplicationHelper
  # Logo component helper methods
  def logo_classes(variant: :default, size: :md, device: :desktop)
    base_classes = "transition-all duration-200"

    # Different size classes for desktop vs mobile
    if device == :mobile
      size_classes = {
        sm: "h-8 w-8",
        md: "h-12 w-12",
        lg: "h-16 w-16",
        xl: "h-20 w-20",
        hero: "h-20 w-20"
      }
    else
      size_classes = {
        sm: "h-8",
        md: "h-12",
        lg: "h-16",
        xl: "h-20",
        hero: "h-24 md:h-32"
      }
    end

    variant_classes = {
      default: "",
      hero: "filter drop-shadow-2xl",
      navigation: "hover:scale-105",
      footer: "opacity-90 hover:opacity-100 transition-opacity"
    }

    [ base_classes, size_classes[size], variant_classes[variant] ].compact.join(" ")
  end

  # Generate logo alt text based on context
  def logo_alt_text(context: :default)
    base_alt = t("brand.logo_alt", default: "Aurora16 Logo")

    case context
    when :hero
      "#{base_alt} - #{t('brand.tagline', default: 'El futuro del desarrollo web')}"
    when :navigation
      "#{base_alt} - #{t('navigation.home', default: 'Inicio')}"
    else
      base_alt
    end
  end

  # Get the appropriate logo file based on context and device
  def logo_file_for_context(context: :default, device: :desktop)
    # For now, use simple fallback logic - can be enhanced later with actual logo files
    case context
    when :hero
      device == :mobile ? "logo-mobile.png" : "logo-desktop.png"
    when :navigation
      device == :mobile ? "logo-mobile.png" : "logo-desktop.png"
    when :footer
      device == :mobile ? "logo-mobile.png" : "logo-desktop.png"
    else
      device == :mobile ? "logo-mobile.png" : "logo-desktop.png"
    end
  end
end
