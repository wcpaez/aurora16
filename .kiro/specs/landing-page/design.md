# Landing Page System - Design Document

## Overview

The Landing Page System creates a modern, SEO-optimized homepage for Aurora16 using the existing design system, along with static pages for terms and privacy. The system integrates HighVoltage for static page management, implements comprehensive I18n support with Spanish as the default locale, and includes responsive logo display and SEO optimization.

## Architecture

### System Components
```
Landing Page System
├── Controllers
│   ├── PagesController (landing page)
│   └── HighVoltage::PagesController (static pages)
├── Views
│   ├── Landing Page Components
│   │   ├── Hero Section
│   │   ├── Features Section
│   │   ├── CTA Section
│   │   └── Footer
│   ├── Static Pages
│   │   ├── Terms of Service
│   │   └── Privacy Policy
│   └── Shared Components
│       ├── Navigation
│       ├── Logo Component
│       └── SEO Meta Tags
├── I18n System
│   ├── Spanish Locale (default)
│   ├── Translation Files
│   └── Locale Configuration
└── SEO System
    ├── Meta Tags Helper
    ├── Open Graph Tags
    ├── Twitter Cards
    └── Structured Data
```

### Technology Stack Integration
- **Rails 8.0.3**: Main framework with Hotwire (Turbo + Stimulus)
- **HighVoltage**: Static page management
- **Design System**: Existing TailwindCSS-based components
- **I18n**: Rails internationalization with Spanish default
- **SEO**: Meta tags, Open Graph, Twitter Cards, structured data

## Components and Interfaces

### Landing Page Structure

#### Hero Section
```erb
<!-- Hero section with gradient background and main CTA -->
<section class="relative min-h-screen flex items-center justify-center bg-cosmic-gradient overflow-hidden">
  <!-- Background effects -->
  <div class="absolute inset-0 bg-magical-gradient opacity-20"></div>
  <div class="absolute inset-0 bg-[url('/assets/grid-pattern.svg')] opacity-10"></div>

  <!-- Content -->
  <div class="relative z-10 max-w-4xl mx-auto text-center px-6">
    <!-- Logo -->
    <%= render 'shared/logo', variant: :hero %>

    <!-- Main headline -->
    <h1 class="<%= text_classes(variant: :heading, size: '5xl', weight: :bold, color: :white, magical: true) %> mb-6">
      <%= t('landing.hero.title') %>
    </h1>

    <!-- Subtitle -->
    <p class="<%= text_classes(size: 'xl', color: :white) %> mb-8 max-w-2xl mx-auto">
      <%= t('landing.hero.subtitle') %>
    </p>

    <!-- CTA buttons -->
    <div class="flex flex-col sm:flex-row gap-4 justify-center">
      <%= link_to t('landing.hero.primary_cta'), '#',
          class: button_classes(variant: :primary, size: :lg, magical: true) %>
      <%= link_to t('landing.hero.secondary_cta'), '#',
          class: button_classes(variant: :outline, size: :lg) %>
    </div>
  </div>
</section>
```

#### Features Section
```erb
<!-- Features section showcasing key benefits -->
<section class="py-20 bg-neutral-50">
  <div class="max-w-6xl mx-auto px-6">
    <div class="text-center mb-16">
      <h2 class="<%= text_classes(variant: :heading, size: '4xl', weight: :bold) %> mb-4">
        <%= t('landing.features.title') %>
      </h2>
      <p class="<%= text_classes(size: 'xl', color: :muted) %> max-w-2xl mx-auto">
        <%= t('landing.features.subtitle') %>
      </p>
    </div>

    <!-- Feature grid -->
    <div class="grid md:grid-cols-3 gap-8">
      <% t('landing.features.items').each do |feature| %>
        <div class="<%= card_classes(padding: :lg, shadow: :md) %> text-center hover:shadow-xl transition-shadow">
          <div class="w-16 h-16 mx-auto mb-6 bg-primary-100 rounded-full flex items-center justify-center">
            <%= render 'shared/icon', name: feature[:icon], class: 'w-8 h-8 text-primary-600' %>
          </div>
          <h3 class="<%= text_classes(variant: :heading, size: 'xl', weight: :semibold) %> mb-4">
            <%= feature[:title] %>
          </h3>
          <p class="<%= text_classes(color: :muted) %>">
            <%= feature[:description] %>
          </p>
        </div>
      <% end %>
    </div>
  </div>
</section>
```

#### Call-to-Action Section
```erb
<!-- Final CTA section -->
<section class="py-20 bg-primary-600">
  <div class="max-w-4xl mx-auto text-center px-6">
    <h2 class="<%= text_classes(variant: :heading, size: '4xl', weight: :bold, color: :white) %> mb-6">
      <%= t('landing.cta.title') %>
    </h2>
    <p class="<%= text_classes(size: 'xl', color: :white) %> mb-8 opacity-90">
      <%= t('landing.cta.subtitle') %>
    </p>
    <div class="flex flex-col sm:flex-row gap-4 justify-center">
      <%= link_to t('landing.cta.primary_button'), '#',
          class: button_classes(variant: :secondary, size: :lg) %>
      <%= link_to t('landing.cta.secondary_button'), '#',
          class: button_classes(variant: :ghost, size: :lg) + ' text-white border-white hover:bg-white hover:text-primary-600' %>
    </div>
  </div>
</section>
```

### Logo Component System

#### Responsive Logo Component
```erb
<!-- app/views/shared/_logo.html.erb -->
<div class="logo-container" data-controller="responsive-logo">
  <!-- Desktop logo -->
  <div class="hidden md:block" data-responsive-logo-target="desktop">
    <%= image_tag 'logo-desktop.png',
        alt: t('brand.logo_alt'),
        class: logo_classes(variant: variant, size: size),
        loading: 'eager' %>
  </div>

  <!-- Mobile logo -->
  <div class="block md:hidden" data-responsive-logo-target="mobile">
    <%= image_tag 'logo-mobile.png',
        alt: t('brand.logo_alt'),
        class: logo_classes(variant: variant, size: size),
        loading: 'eager' %>
  </div>
</div>
```

#### Logo Helper Methods
```ruby
# app/helpers/application_helper.rb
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

  [base_classes, size_classes[size], variant_classes[variant]].compact.join(" ")
end
```

### Navigation System

#### Main Navigation
```erb
<!-- app/views/shared/_navigation.html.erb -->
<nav class="fixed top-0 left-0 right-0 z-50 bg-white/95 backdrop-blur-sm border-b border-neutral-200"
     data-controller="navigation">
  <div class="max-w-6xl mx-auto px-6">
    <div class="flex items-center justify-between h-16">
      <!-- Logo -->
      <div class="flex-shrink-0">
        <%= link_to root_path, class: "block" do %>
          <%= render 'shared/logo', variant: :navigation, size: :md %>
        <% end %>
      </div>

      <!-- Navigation links -->
      <div class="hidden md:flex items-center space-x-8">
        <%= link_to t('navigation.features'), '#features',
            class: "text-neutral-700 hover:text-primary-600 transition-colors" %>
        <%= link_to t('navigation.pricing'), '#pricing',
            class: "text-neutral-700 hover:text-primary-600 transition-colors" %>
        <%= link_to t('navigation.docs'), '#docs',
            class: "text-neutral-700 hover:text-primary-600 transition-colors" %>
      </div>

      <!-- CTA button -->
      <div class="flex items-center space-x-4">
        <%= link_to t('navigation.get_started'), '#',
            class: button_classes(variant: :primary, size: :sm) %>
      </div>

      <!-- Mobile menu button -->
      <button class="md:hidden p-2" data-action="click->navigation#toggleMobile">
        <%= render 'shared/icon', name: 'menu', class: 'w-6 h-6' %>
      </button>
    </div>

    <!-- Mobile menu -->
    <div class="md:hidden hidden" data-navigation-target="mobileMenu">
      <div class="py-4 space-y-4">
        <%= link_to t('navigation.features'), '#features',
            class: "block text-neutral-700 hover:text-primary-600" %>
        <%= link_to t('navigation.pricing'), '#pricing',
            class: "block text-neutral-700 hover:text-primary-600" %>
        <%= link_to t('navigation.docs'), '#docs',
            class: "block text-neutral-700 hover:text-primary-600" %>
        <div class="pt-4">
          <%= link_to t('navigation.get_started'), '#',
              class: button_classes(variant: :primary, size: :sm) + ' w-full' %>
        </div>
      </div>
    </div>
  </div>
</nav>
```

### SEO System

#### SEO Helper Methods
```ruby
# app/helpers/seo_helper.rb
module SeoHelper
  def seo_meta_tags(page_data = {})
    defaults = {
      title: t('seo.default.title'),
      description: t('seo.default.description'),
      keywords: t('seo.default.keywords'),
      image: asset_url('og-image.jpg'),
      url: request.original_url,
      type: 'website',
      locale: I18n.locale,
      site_name: t('brand.name')
    }

    data = defaults.merge(page_data)

    content_for :head do
      render 'shared/seo_meta_tags', data: data
    end
  end

  def structured_data(type, data)
    content_for :head do
      tag.script type: 'application/ld+json' do
        generate_structured_data(type, data).to_json.html_safe
      end
    end
  end

  private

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
        "address": data[:address]
      }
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
      }
    end
  end
end
```

#### SEO Meta Tags Partial
```erb
<!-- app/views/shared/_seo_meta_tags.html.erb -->
<!-- Basic meta tags -->
<title><%= data[:title] %></title>
<meta name="description" content="<%= data[:description] %>">
<meta name="keywords" content="<%= data[:keywords] %>">
<meta name="author" content="<%= data[:author] || t('brand.name') %>">
<meta name="robots" content="index, follow">
<link rel="canonical" href="<%= data[:url] %>">

<!-- Open Graph tags -->
<meta property="og:title" content="<%= data[:title] %>">
<meta property="og:description" content="<%= data[:description] %>">
<meta property="og:image" content="<%= data[:image] %>">
<meta property="og:url" content="<%= data[:url] %>">
<meta property="og:type" content="<%= data[:type] %>">
<meta property="og:locale" content="<%= data[:locale] %>">
<meta property="og:site_name" content="<%= data[:site_name] %>">

<!-- Twitter Card tags -->
<meta name="twitter:card" content="summary_large_image">
<meta name="twitter:title" content="<%= data[:title] %>">
<meta name="twitter:description" content="<%= data[:description] %>">
<meta name="twitter:image" content="<%= data[:image] %>">
<meta name="twitter:site" content="<%= data[:twitter_handle] %>">

<!-- Additional meta tags -->
<meta name="theme-color" content="<%= DesignTokens.color(:primary, 500) %>">
<meta name="msapplication-TileColor" content="<%= DesignTokens.color(:primary, 500) %>">
```

## Data Models

### I18n Configuration

#### Locale Configuration
```ruby
# config/application.rb
config.i18n.default_locale = :es
config.i18n.available_locales = [:es, :en]
config.time_zone = 'Lima'
config.i18n.fallbacks = { es: :en }
```

#### Spanish Translation Files
```yaml
# config/locales/es.yml
es:
  brand:
    name: "Aurora16"
    tagline: "El futuro del desarrollo web"
    logo_alt: "Logo de Aurora16"

  landing:
    hero:
      title: "El IDE con IA para prototipo a producción"
      subtitle: "Aurora16 te ayuda a hacer tu mejor trabajo trayendo estructura al desarrollo con IA mediante desarrollo dirigido por especificaciones."
      primary_cta: "Comenzar Gratis"
      secondary_cta: "Ver Demo"

    features:
      title: "Características Poderosas"
      subtitle: "Todo lo que necesitas para construir aplicaciones web modernas"
      items:
        - title: "Desarrollo con IA"
          description: "Asistente inteligente que entiende tu código y contexto"
          icon: "brain"
        - title: "Especificaciones Claras"
          description: "Metodología estructurada para proyectos complejos"
          icon: "document"
        - title: "Despliegue Rápido"
          description: "De prototipo a producción en minutos"
          icon: "rocket"

    cta:
      title: "¿Listo para transformar tu desarrollo?"
      subtitle: "Únete a miles de desarrolladores que ya usan Aurora16"
      primary_button: "Empezar Ahora"
      secondary_button: "Contactar Ventas"

  navigation:
    features: "Características"
    pricing: "Precios"
    docs: "Documentación"
    get_started: "Comenzar"

  seo:
    default:
      title: "Aurora16 - IDE con IA para Desarrollo Web Moderno"
      description: "Plataforma de desarrollo web con inteligencia artificial que acelera tu flujo de trabajo desde prototipo hasta producción."
      keywords: "desarrollo web, inteligencia artificial, IDE, Rails, prototipo, producción"

  static_pages:
    terms:
      title: "Términos de Servicio"
      last_updated: "Última actualización"
    privacy:
      title: "Política de Privacidad"
      last_updated: "Última actualización"

  footer:
    company: "Empresa"
    product: "Producto"
    resources: "Recursos"
    legal: "Legal"
    copyright: "© %{year} Aurora16. Todos los derechos reservados."
```

### HighVoltage Configuration

#### HighVoltage Setup
```ruby
# config/initializers/high_voltage.rb
HighVoltage.configure do |config|
  config.home_page = 'home'
  config.route_drawer = HighVoltage::RouteDrawers::Root
  config.routes = false
  config.content_path = 'pages/'
end
```

#### Static Page Structure
```
app/views/pages/
├── terms.html.erb
├── privacy.html.erb
└── shared/
    ├── _page_header.html.erb
    └── _page_footer.html.erb
```

## Error Handling

### I18n Fallbacks
- Spanish as primary language with English fallback
- Missing translation handling with development warnings
- Graceful degradation for unsupported locales

### SEO Fallbacks
- Default meta tags when page-specific data is missing
- Fallback images for social sharing
- Canonical URL generation for all pages

### Logo Loading
- Optimized image formats (SVG preferred, PNG fallback)
- Lazy loading for non-critical images
- Alt text for accessibility compliance

### Responsive Design
- Mobile-first approach with progressive enhancement
- Breakpoint-based logo switching
- Touch-friendly navigation on mobile devices

## Testing Strategy

### SEO Testing
- Meta tag presence and content validation
- Open Graph and Twitter Card validation
- Structured data markup testing
- Canonical URL verification

### I18n Testing
- Translation key coverage testing
- Locale switching functionality
- Timezone handling verification
- Fallback behavior testing

### Responsive Testing
- Logo display across different screen sizes
- Navigation functionality on mobile devices
- Touch interaction testing
- Cross-browser compatibility

### Performance Testing
- Page load speed optimization
- Image optimization and lazy loading
- Critical CSS extraction
- JavaScript bundle size monitoring

### Accessibility Testing
- WCAG 2.1 AA compliance
- Screen reader compatibility
- Keyboard navigation support
- Color contrast validation

## Implementation Guidelines

### File Structure
```
app/
├── controllers/
│   └── pages_controller.rb
├── views/
│   ├── layouts/
│   │   └── application.html.erb (updated)
│   ├── pages/
│   │   ├── home.html.erb
│   │   ├── terms.html.erb
│   │   └── privacy.html.erb
│   └── shared/
│       ├── _navigation.html.erb
│       ├── _logo.html.erb
│       ├── _seo_meta_tags.html.erb
│       └── _footer.html.erb
├── helpers/
│   ├── seo_helper.rb
│   └── application_helper.rb (updated)
├── javascript/
│   └── controllers/
│       ├── navigation_controller.js
│       └── responsive_logo_controller.js
└── assets/
    └── images/
        ├── logo-desktop.png
        ├── logo-mobile.png
        └── og-image.jpg

config/
├── locales/
│   ├── es.yml
│   └── en.yml
├── initializers/
│   └── high_voltage.rb
└── routes.rb (updated)
```

### Performance Optimizations
- Critical CSS inlining for above-the-fold content
- Image optimization with WebP format support
- Lazy loading for non-critical images
- Preload hints for important resources

### SEO Best Practices
- Semantic HTML structure
- Proper heading hierarchy (H1-H6)
- Alt text for all images
- Internal linking strategy
- XML sitemap generation

### Accessibility Compliance
- ARIA labels for interactive elements
- Focus management for keyboard navigation
- Color contrast ratios meeting WCAG standards
- Screen reader friendly content structure
