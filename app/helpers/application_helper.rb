module ApplicationHelper
  # Logo component helper methods
  def logo_classes(variant: :default, size: :md)
    base_classes = "transition-all duration-200"

    size_classes = {
      sm: "h-8",
      md: "h-12",
      lg: "h-16",
      xl: "h-20",
      hero: "h-24 md:h-32"
    }

    variant_classes = {
      default: "",
      hero: "filter drop-shadow-2xl",
      navigation: "hover:scale-105"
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

  # Check if an asset exists in the asset pipeline
  def asset_exists?(path)
    Rails.application.assets&.find_asset(path).present? ||
      File.exist?(Rails.root.join("app", "assets", "images", path))
  end

  # Get the appropriate logo file based on context and device
  def logo_file_for_context(context: :default, device: :desktop)
    context_files = {
      hero: device == :mobile ? "logo-hero-mobile.png" : "logo-hero.png",
      navigation: device == :mobile ? "logo-navigation-mobile.png" : "logo-navigation.png",
      footer: device == :mobile ? "logo-footer-mobile.png" : "logo-footer.png",
      default: device == :mobile ? "logo-mobile.png" : "logo-desktop.png"
    }

    preferred_file = context_files[context]
    fallback_file = device == :mobile ? "logo-mobile.png" : "logo-desktop.png"

    # Return preferred file if it exists, otherwise fallback
    asset_exists?(preferred_file) ? preferred_file : fallback_file
  end
end
