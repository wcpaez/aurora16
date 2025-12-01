# frozen_string_literal: true

module SeoHelper
  # Main method to set SEO meta tags for a page
  def seo_meta_tags(page_data = {})
    defaults = {
      title: t("seo.default.title"),
      description: t("seo.default.description"),
      keywords: t("seo.default.keywords"),
      image: asset_url("og-image.jpg"),
      url: request.original_url,
      type: "website",
      locale: I18n.locale.to_s,
      site_name: t("brand.name"),
      author: t("brand.name"),
      twitter_handle: "@aurora16"
    }

    data = defaults.merge(page_data)

    content_for :head do
      generate_meta_tags(data)
    end
  end

  # Generate structured data for better search visibility
  def structured_data(type, data)
    content_for :structured_data do
      tag.script type: "application/ld+json" do
        generate_structured_data(type, data).to_json.html_safe
      end
    end
  end

  # Generate Open Graph meta tags
  def open_graph_tags(data)
    tags = []

    tags << tag.meta(property: "og:title", content: data[:title]) if data[:title]
    tags << tag.meta(property: "og:description", content: data[:description]) if data[:description]
    tags << tag.meta(property: "og:image", content: data[:image]) if data[:image]
    tags << tag.meta(property: "og:url", content: data[:url]) if data[:url]
    tags << tag.meta(property: "og:type", content: data[:type] || "website")
    tags << tag.meta(property: "og:locale", content: data[:locale] || I18n.locale.to_s)
    tags << tag.meta(property: "og:site_name", content: data[:site_name]) if data[:site_name]

    safe_join(tags, "\n")
  end

  # Generate Twitter Card meta tags
  def twitter_card_tags(data)
    tags = []

    tags << tag.meta(name: "twitter:card", content: "summary_large_image")
    tags << tag.meta(name: "twitter:title", content: data[:title]) if data[:title]
    tags << tag.meta(name: "twitter:description", content: data[:description]) if data[:description]
    tags << tag.meta(name: "twitter:image", content: data[:image]) if data[:image]
    tags << tag.meta(name: "twitter:site", content: data[:twitter_handle]) if data[:twitter_handle]

    safe_join(tags, "\n")
  end

  # Generate canonical URL tag
  def canonical_url_tag(url = nil)
    canonical_url = url || request.original_url
    tag.link(rel: "canonical", href: canonical_url)
  end

  # Generate theme color meta tag
  def theme_color_tag(color = nil)
    theme_color = color || (defined?(DesignTokens) ? DesignTokens.color(:primary, 500) : "#3B82F6")
    tag.meta(name: "theme-color", content: theme_color)
  end

  # Generate Schema.org Review microdata for testimonials
  def review_microdata(author:, review_body:, item_reviewed:, image: nil)
    {
      "@context": "https://schema.org",
      "@type": "Review",
      "author": {
        "@type": "Person",
        "name": author
      },
      "reviewBody": review_body,
      "itemReviewed": {
        "@type": "Product",
        "name": item_reviewed
      },
      "image": image
    }.compact
  end

  # Generate Schema.org Article microdata for trust pages
  def article_microdata(headline:, description:, author:, publisher_name:, publisher_logo:, date_published: nil, date_modified: nil)
    {
      "@context": "https://schema.org",
      "@type": "Article",
      "headline": headline,
      "description": description,
      "author": {
        "@type": "Organization",
        "name": author
      },
      "publisher": {
        "@type": "Organization",
        "name": publisher_name,
        "logo": {
          "@type": "ImageObject",
          "url": publisher_logo
        }
      },
      "datePublished": date_published || Time.current.iso8601,
      "dateModified": date_modified || Time.current.iso8601
    }.compact
  end

  # Generate microdata attributes for inline HTML
  # Returns a hash suitable for use with Rails tag helpers
  def microdata_attrs(itemtype:, itemprop: nil)
    attrs = { itemscope: true, itemtype: "https://schema.org/#{itemtype}" }
    attrs[:itemprop] = itemprop if itemprop
    attrs
  end

  # Generate microdata attributes as an HTML string for use in plain HTML tags
  def microdata_attrs_string(itemtype:, itemprop: nil)
    attrs = microdata_attrs(itemtype: itemtype, itemprop: itemprop)
    attrs.map { |k, v| v == true ? k.to_s : "#{k}=\"#{ERB::Util.html_escape(v)}\"" }.join(" ")
  end

  private

  # Generate all meta tags for SEO
  def generate_meta_tags(data)
    tags = []

    # Basic meta tags
    tags << tag.title(data[:title])
    tags << tag.meta(name: "description", content: data[:description])
    tags << tag.meta(name: "keywords", content: data[:keywords])
    tags << tag.meta(name: "author", content: data[:author])
    tags << tag.meta(name: "robots", content: "index, follow")

    # Canonical URL
    tags << canonical_url_tag(data[:url])

    # Open Graph tags
    tags << tag.meta(property: "og:title", content: data[:title])
    tags << tag.meta(property: "og:description", content: data[:description])
    tags << tag.meta(property: "og:image", content: data[:image])
    tags << tag.meta(property: "og:url", content: data[:url])
    tags << tag.meta(property: "og:type", content: data[:type])
    tags << tag.meta(property: "og:locale", content: data[:locale])
    tags << tag.meta(property: "og:site_name", content: data[:site_name])

    # Twitter Card tags
    tags << tag.meta(name: "twitter:card", content: "summary_large_image")
    tags << tag.meta(name: "twitter:title", content: data[:title])
    tags << tag.meta(name: "twitter:description", content: data[:description])
    tags << tag.meta(name: "twitter:image", content: data[:image])
    tags << tag.meta(name: "twitter:site", content: data[:twitter_handle]) if data[:twitter_handle]

    # Theme color and mobile meta tags
    tags << theme_color_tag
    tags << tag.meta(name: "msapplication-TileColor", content: "#3B82F6")
    tags << tag.meta(name: "apple-mobile-web-app-capable", content: "yes")
    tags << tag.meta(name: "apple-mobile-web-app-status-bar-style", content: "default")
    tags << tag.meta(name: "apple-mobile-web-app-title", content: data[:site_name])

    # Additional SEO meta tags
    tags << tag.meta(name: "language", content: data[:locale])
    tags << tag.meta(name: "revisit-after", content: "7 days")
    tags << tag.meta(name: "distribution", content: "global")
    tags << tag.meta(name: "rating", content: "general")

    # Favicon and app icons
    tags << tag.link(rel: "icon", type: "image/png", href: asset_path("icon.png"))
    tags << tag.link(rel: "apple-touch-icon", href: asset_path("icon.png"))

    # Performance optimizations
    tags << tag.link(rel: "preconnect", href: "https://fonts.googleapis.com")
    tags << tag.link(rel: "preconnect", href: "https://fonts.gstatic.com", crossorigin: true)
    tags << tag.link(rel: "dns-prefetch", href: "//fonts.googleapis.com")
    tags << tag.link(rel: "dns-prefetch", href: "//fonts.gstatic.com")

    safe_join(tags, "\n")
  end

  # Generate structured data based on type
  def generate_structured_data(type, data)
    case type
    when :organization
      {
        "@context": "https://schema.org",
        "@type": "Organization",
        "name": data[:name],
        "url": data[:url],
        "logo": data[:logo],
        "description": data[:description],
        "address": data[:address],
        "contactPoint": data[:contact_point],
        "sameAs": data[:social_links]
      }.compact
    when :website
      {
        "@context": "https://schema.org",
        "@type": "WebSite",
        "name": data[:name],
        "url": data[:url],
        "description": data[:description],
        "potentialAction": {
          "@type": "SearchAction",
          "target": "#{data[:url]}/search?q={search_term_string}",
          "query-input": "required name=search_term_string"
        }
      }.compact
    when :webpage
      {
        "@context": "https://schema.org",
        "@type": "WebPage",
        "name": data[:name],
        "description": data[:description],
        "url": data[:url],
        "isPartOf": {
          "@type": "WebSite",
          "name": data[:site_name],
          "url": data[:site_url]
        },
        "datePublished": data[:date_published],
        "dateModified": data[:date_modified]
      }.compact
    when :article
      # If data is already formatted (from article_microdata helper), return as-is
      if data.is_a?(Hash) && data[:"@type"] == "Article"
        data
      else
        # Otherwise, build Article structured data from raw data
        {
          "@context": "https://schema.org",
          "@type": "Article",
          "headline": data[:headline],
          "description": data[:description],
          "author": data[:author],
          "publisher": data[:publisher],
          "datePublished": data[:date_published],
          "dateModified": data[:date_modified]
        }.compact
      end
    else
      # If data already has @context and @type, it's pre-formatted structured data
      if data.is_a?(Hash) && data[:"@context"] && data[:"@type"]
        data
      else
        {}
      end
    end
  end
end
