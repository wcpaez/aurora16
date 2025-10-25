module ApplicationHelper
  # Logo component helper methods
  def logo_classes(variant: :default, size: :md, device: :desktop)
    # Sin transiciones ni animaciones - solo altura con ancho automático
    size_classes = {
      sm: "h-10 w-auto",
      md: "h-12 w-auto",
      lg: "h-16 w-auto",
      xl: "h-20 w-auto",
      hero: "h-24 md:h-32 w-auto"
    }

    variant_classes = {
      default: "",
      hero: "filter drop-shadow-2xl",
      navigation: "",
      footer: ""
    }

    [ size_classes[size], variant_classes[variant] ].compact.join(" ")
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

  # Breadcrumb helper methods
  def breadcrumb_item(text, url = nil, active: false)
    {
      text: text,
      url: url,
      active: active
    }
  end

  def render_breadcrumbs(items)
    return if items.blank?

    render partial: "shared/breadcrumbs", locals: { items: items }
  end
end
