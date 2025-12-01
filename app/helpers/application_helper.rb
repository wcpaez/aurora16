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
    # Using single logo.png for all contexts
    "logo.png"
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

  # Optimized image helper with WebP support and lazy loading
  # Usage: optimized_image_tag("logo.png", alt: "Logo", width: 500, height: 500, loading: "lazy")
  def optimized_image_tag(source, options = {})
    # Extract options
    alt = options.delete(:alt) || ""
    width = options.delete(:width)
    height = options.delete(:height)
    loading = options.delete(:loading) || "eager" # Default to eager for above-fold images
    css_class = options.delete(:class) || ""
    
    # Determine WebP source
    webp_source = source.sub(/\.(png|jpg|jpeg)$/i, '.webp')
    
    # Build picture tag with WebP and fallback
    content_tag(:picture) do
      concat tag.source(srcset: asset_path(webp_source), type: "image/webp")
      concat image_tag(source, 
        alt: alt, 
        width: width, 
        height: height, 
        loading: loading,
        class: css_class,
        **options
      )
    end
  end

  # Safe translation helper with error handling
  # Usage: safe_translate('key.path', default: 'Fallback text')
  def safe_translate(key, options = {})
    I18n.t(key, **options.merge(raise: true))
  rescue I18n::MissingTranslationData => e
    Rails.logger.warn("Missing translation: #{key}")
    
    # In test environment, raise exception to catch missing translations early
    raise e if Rails.env.test?
    
    # In development, return placeholder text
    if Rails.env.development?
      "[Translation missing: #{key}]"
    else
      # In production, return default if provided, otherwise empty string
      options[:default] || ""
    end
  end

  # Safe image tag helper with asset existence check
  # Usage: safe_image_tag('path/to/image.png', alt: 'Description', width: 100, height: 100)
  def safe_image_tag(path, options = {})
    alt = options[:alt] || "Image"
    
    # Check if asset exists in the asset pipeline
    if asset_exists?(path)
      image_tag(path, **options)
    else
      Rails.logger.warn("Missing image asset: #{path}")
      
      # Serve placeholder image with descriptive alt text
      placeholder_alt = "#{alt} (placeholder - original image not found)"
      image_tag('placeholder.svg', **options.merge(alt: placeholder_alt))
    end
  end

  private

  # Check if an asset exists in the asset pipeline
  def asset_exists?(path)
    # In Rails 8 with Propshaft, check if the asset can be resolved
    begin
      Rails.application.assets.load_path.find(path).present?
    rescue
      # Fallback: check if file exists in app/assets/images
      File.exist?(Rails.root.join('app', 'assets', 'images', path))
    end
  end
end
