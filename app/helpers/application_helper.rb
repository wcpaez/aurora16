module ApplicationHelper
  # Render markdown content as HTML
  # Uses Redcarpet with safe defaults for user-generated content
  def markdown(text)
    return "" if text.blank?

    # Normalize escaped newlines to actual newlines
    normalized_text = text.gsub('\n', "\n")

    renderer = Redcarpet::Render::HTML.new(
      hard_wrap: true,
      link_attributes: { target: "_blank", rel: "noopener noreferrer" }
    )

    markdown = Redcarpet::Markdown.new(
      renderer,
      autolink: true,
      tables: true,
      fenced_code_blocks: true,
      strikethrough: true,
      superscript: true,
      underline: true,
      highlight: true,
      no_intra_emphasis: true,
      space_after_headers: true
    )

    markdown.render(normalized_text).html_safe
  end

  # Format text that contains list-like items as an HTML list
  # Detects patterns:
  # 1. Dash-separated: "Item 1 - Item 2 - Item 3"
  # 2. Starting with dash: "- Item 1 - Item 2"
  # 3. Multiple sentences that look like list items (start with verb, end with period)
  def format_list_content(text)
    return "" if text.blank?

    # Pattern 1: Dash-separated items
    if text.match?(/\s+-\s+/) || text.start_with?("- ")
      items = text.split(/\s*-\s+/).map(&:strip).reject(&:blank?)
      return build_list(items) if items.length >= 2
    end

    # Pattern 2: Multiple sentences (3+ sentences that could be list items)
    # Split by ". " followed by uppercase letter (new sentence)
    sentences = text.split(/\.\s+(?=[A-ZÁÉÍÓÚÑ])/).map(&:strip).reject(&:blank?)
    if sentences.length >= 3
      # Clean up: remove trailing period if present, then add it back consistently
      items = sentences.map { |s| s.sub(/\.\z/, "") }
      return build_list(items)
    end

    text
  end

  private

  def build_list(items)
    list_items = items.map { |item| content_tag(:li, item) }.join.html_safe
    content_tag(:ul, list_items, class: "hanging-list")
  end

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

  # SEO helper methods
  def set_meta_tags(title: nil, description: nil, keywords: nil, og_image: nil)
    content_for(:title, title) if title.present?
    content_for(:description, description) if description.present?
    content_for(:keywords, keywords) if keywords.present?

    # Open Graph tags
    content_for(:og_title, title) if title.present?
    content_for(:og_description, description) if description.present?
    content_for(:og_image, og_image) if og_image.present?

    # Twitter tags
    content_for(:twitter_title, title) if title.present?
    content_for(:twitter_description, description) if description.present?
    content_for(:twitter_image, og_image) if og_image.present?
  end
end

  # Learning session section titles
  def section_title(section_type)
    titles = {
      "general_info" => "Información General",
      "didactic_sequence" => "Secuencia Didáctica",
      "evaluation_activities" => "Actividades de Evaluación",
      "checklist" => "Lista de Cotejo"
    }
    titles[section_type.to_s] || section_type.to_s.titleize
  end

  # Section-specific placeholders for the regenerate-with-AI modal textarea.
  def section_regenerate_placeholder(section_type)
    placeholders = {
      "didactic_sequence" => "Ej: Que las actividades del momento INICIO sean más dinámicas; añade más tiempo al PROCESO; enfatiza la metacognición en el CIERRE...",
      "evaluation_activities" => "Ej: Incluye una evaluación diagnóstica al INICIO; usa rúbrica en lugar de lista de cotejo; ajusta los porcentajes para dar más peso al producto final...",
      "checklist" => "Ej: Agrega criterios para la defensa del producto; enfócate en criterios procedimentales; reduce a 6 criterios clave; usa verbos más específicos del área técnica..."
    }
    placeholders[section_type.to_s] || "Describe los ajustes que quieres aplicar al regenerar esta sección..."
  end
