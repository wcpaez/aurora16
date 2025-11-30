# Design Document

## Overview

This design document outlines the implementation strategy for SEO optimizations on the Aurora16 landing page. The solution focuses on three main areas: semantic HTML improvements, Schema.org structured data implementation, and creation of dedicated trust pillar pages with clean URL architecture. The design follows Rails conventions, leverages existing SEO helpers, and maintains the Neo-Academia Institucional design system.

## Architecture

### High-Level Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                     Landing Page (home.html.erb)            │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐     │
│  │  Institutes  │  │ Testimonials │  │    Trust     │     │
│  │   Section    │  │   Section    │  │   Section    │     │
│  │              │  │              │  │              │     │
│  │ • Alt text   │  │ • Schema.org │  │ • Clean URLs │     │
│  │ • h3 tags    │  │   Review     │  │ • h3 tags    │     │
│  │ • Optimized  │  │ • Avatars    │  │              │     │
│  │   images     │  │   128x128    │  │              │     │
│  └──────────────┘  └──────────────┘  └──────────────┘     │
└─────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────┐
│              Trust Detail Pages (New)                       │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐     │
│  │ Cumplimiento │  │  Gobernanza  │  │ Acreditación │     │
│  │              │  │              │  │              │     │
│  │ • h1 unique  │  │ • h1 unique  │  │ • h1 unique  │     │
│  │ • Schema.org │  │ • Schema.org │  │ • Schema.org │     │
│  │   Article    │  │   Article    │  │   Article    │     │
│  │ • h2/h3      │  │ • h2/h3      │  │ • h2/h3      │     │
│  │   hierarchy  │  │   hierarchy  │  │   hierarchy  │     │
│  └──────────────┘  └──────────────┘  └──────────────┘     │
└─────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────┐
│                    Supporting Components                     │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐     │
│  │  SEO Helper  │  │ i18n Spanish │  │   Routes     │     │
│  │              │  │  Translations│  │              │     │
│  │ • Review     │  │              │  │ /confianza/* │     │
│  │   microdata  │  │ • Alt texts  │  │              │     │
│  │ • Article    │  │ • Headings   │  │              │     │
│  │   microdata  │  │ • Meta desc  │  │              │     │
│  └──────────────┘  └──────────────┘  └──────────────┘     │
└─────────────────────────────────────────────────────────────┘
```

### Component Interaction Flow

1. **Landing Page Rendering**: PagesController#home renders home.html.erb with SEO-optimized sections
2. **Schema.org Injection**: SEO helper methods generate structured data JSON-LD blocks
3. **Trust Links**: Users click trust section cards → routed to dedicated pages
4. **Trust Pages**: TrustController renders detail pages with Article structured data
5. **Image Optimization**: Asset pipeline serves optimized images with proper dimensions

## Components and Interfaces

### 1. Enhanced SEO Helper

**Location**: `app/helpers/seo_helper.rb`

**New Methods**:

```ruby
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
def microdata_attrs(itemtype:, itemprop: nil)
  attrs = { itemscope: true, itemtype: "https://schema.org/#{itemtype}" }
  attrs[:itemprop] = itemprop if itemprop
  attrs
end
```

### 2. Trust Controller

**Location**: `app/controllers/trust_controller.rb` (new file)

**Responsibilities**:
- Render trust detail pages (cumplimiento, gobernanza, acreditacion)
- Set SEO meta tags for each page
- Provide structured data for Article schema

**Interface**:

```ruby
class TrustController < ApplicationController
  def cumplimiento
    @page_data = {
      title: t('trust.cumplimiento.seo_title'),
      description: t('trust.cumplimiento.meta_description'),
      url: trust_cumplimiento_url
    }
  end

  def gobernanza
    @page_data = {
      title: t('trust.gobernanza.seo_title'),
      description: t('trust.gobernanza.meta_description'),
      url: trust_gobernanza_url
    }
  end

  def acreditacion
    @page_data = {
      title: t('trust.acreditacion.seo_title'),
      description: t('trust.acreditacion.meta_description'),
      url: trust_acreditacion_url
    }
  end
end
```

### 3. Routes Configuration

**Location**: `config/routes.rb`

**New Routes**:

```ruby
# Trust institutional pages
scope :confianza, as: :trust do
  get 'cumplimiento', to: 'trust#cumplimiento', as: :cumplimiento
  get 'gobernanza', to: 'trust#gobernanza', as: :gobernanza
  get 'acreditacion', to: 'trust#acreditacion', as: :acreditacion
end
```

### 4. View Templates

**Landing Page Updates**: `app/views/pages/home.html.erb`

**Institutes Section**:
- Add descriptive alt attributes to institute logos
- Wrap each institute in semantic `<article>` tag
- Use `<h3>` tags with optimized text

**Testimonials Section**:
- Add Schema.org Review microdata using inline attributes
- Include `itemprop` attributes for author, reviewBody, itemReviewed
- Add descriptive alt text to avatars

**Trust Section**:
- Update card headings to use `<h3>` tags
- Update links to use clean URLs with `rel="follow"`
- Ensure proper semantic structure

**New Trust Detail Pages**:
- `app/views/trust/cumplimiento.html.erb`
- `app/views/trust/gobernanza.html.erb`
- `app/views/trust/acreditacion.html.erb`

Each trust page includes:
- Unique `<h1>` heading
- Schema.org Article structured data
- Content structured with `<h2>` and `<h3>` hierarchy
- Breadcrumb navigation
- Internal meta description

### 5. Shared Components

**Breadcrumb Component**: `app/views/shared/_breadcrumbs.html.erb` (existing)

Enhanced to support trust pages with proper Schema.org BreadcrumbList markup.

## Data Models

### Institute Data Structure

```ruby
# Represents an educational institute displayed on landing page
{
  name: String,              # Full institute name
  short_name: String,        # Short display name
  location: String,          # Geographic location
  logo_path: String,         # Path to logo image (PNG or WebP)
  logo_alt: String,          # Descriptive alt text
  card_heading: String       # Optimized h3 heading text
}
```

### Testimonial Data Structure

```ruby
# Represents a teacher testimonial with Schema.org Review data
{
  author: String,            # Teacher's name
  review_body: String,       # Complete testimonial text
  item_reviewed: String,     # Always "Aurora16"
  avatar_path: String,       # Path to avatar image (128x128)
  avatar_alt: String,        # Descriptive alt text
  role: String               # Teacher's role/subject (optional)
}
```

### Trust Pillar Data Structure

```ruby
# Represents a trust pillar (cumplimiento, gobernanza, acreditacion)
{
  slug: String,              # URL slug (cumplimiento, gobernanza, acreditacion)
  title: String,             # Card title (h3)
  description: String,       # Brief description for card
  seo_title: String,         # Full SEO title for detail page
  meta_description: String,  # Meta description (80-150 chars)
  h1_heading: String,        # Unique h1 for detail page
  content_sections: Array    # Array of content sections with h2/h3 hierarchy
}
```

## Correctness Properties

*A property is a characteristic or behavior that should hold true across all valid executions of a system-essentially, a formal statement about what the system should do. Properties serve as the bridge between human-readable specifications and machine-verifiable correctness guarantees.*

### Property 1: Alt text completeness
*For any* institute logo rendered on the landing page, the image element should include an alt attribute with descriptive text following the format "Logo del [nombre completo del instituto] – [ubicación]"
**Validates: Requirements 1.1**

### Property 2: Heading optimization
*For any* institute card rendered on the landing page, the card should contain an h3 heading element with text following the pattern "[Nombre del Instituto] – Planificación con Aurora16"
**Validates: Requirements 1.2**

### Property 3: Review microdata completeness
*For any* testimonial rendered on the landing page, the testimonial element should include Schema.org Review microdata with all required fields: author, reviewBody, and itemReviewed
**Validates: Requirements 2.1, 2.2, 2.3**

### Property 4: Avatar alt text
*For any* testimonial avatar rendered on the landing page, the image element should include an alt attribute with the text "Foto del docente que brinda el testimonio"
**Validates: Requirements 2.4**

### Property 5: Clean URL structure
*For any* trust section link rendered on the landing page, the href attribute should use clean URL format: /confianza/cumplimiento, /confianza/gobernanza, or /confianza/acreditacion
**Validates: Requirements 3.2**

### Property 6: Trust card heading tags
*For any* trust card rendered on the landing page, the card should use an h3 heading element with one of the optimized texts: "Cumplimiento normativo", "Gobernanza institucional", or "Acreditación y calidad"
**Validates: Requirements 3.1**

### Property 7: Unique h1 per page
*For any* page rendered by the application, the page should contain exactly one h1 heading element
**Validates: Requirements 4.1**

### Property 8: Article structured data completeness
*For any* trust detail page rendered, the page should include Schema.org Article structured data with all required fields: headline, description, author, publisher (with name and logo)
**Validates: Requirements 3.5**

### Property 9: Image dimension optimization
*For any* testimonial avatar image served, the image dimensions should not exceed 128×128 pixels
**Validates: Requirements 2.5, 5.2**

### Property 10: Translation key existence
*For any* SEO-optimized content rendered, all text should be retrieved from i18n translation files with valid translation keys
**Validates: Requirements 7.1, 7.2**

## Error Handling

### Missing Translation Keys

**Scenario**: Translation key not found in i18n files

**Handling**:
- Log warning with missing key information
- Fall back to English translation if available
- Display placeholder text in development mode
- Raise exception in test environment to catch missing translations early

**Implementation**:
```ruby
def safe_translate(key, default: nil)
  I18n.t(key, raise: true)
rescue I18n.MissingTranslationData => e
  Rails.logger.warn("Missing translation: #{key}")
  default || "[Translation missing: #{key}]"
end
```

### Missing Image Assets

**Scenario**: Institute logo or avatar image file not found

**Handling**:
- Serve placeholder image with appropriate dimensions
- Log warning with missing asset path
- Include descriptive alt text even for placeholder
- Display clear error message in development mode

**Implementation**:
```ruby
def safe_image_tag(path, alt:, **options)
  if asset_exists?(path)
    image_tag(path, alt: alt, **options)
  else
    Rails.logger.warn("Missing image asset: #{path}")
    image_tag('placeholder.png', alt: alt, **options)
  end
end
```

### Invalid Schema.org Data

**Scenario**: Structured data contains invalid or missing required fields

**Handling**:
- Validate structured data before rendering
- Log error with validation details
- Skip rendering invalid structured data block
- Ensure page still renders without structured data

**Implementation**:
```ruby
def safe_structured_data(type, data)
  validated_data = validate_structured_data(type, data)
  if validated_data
    structured_data(type, validated_data)
  else
    Rails.logger.error("Invalid structured data for type: #{type}")
    nil
  end
end
```

### Route Not Found

**Scenario**: User navigates to non-existent trust page URL

**Handling**:
- Return 404 Not Found status
- Render custom 404 page with helpful navigation
- Log 404 error for monitoring
- Suggest valid trust pages to user

## Testing Strategy

### Unit Testing

**Framework**: Minitest (Rails default)

**Test Coverage**:

1. **SEO Helper Tests** (`test/helpers/seo_helper_test.rb`):
   - Test `review_microdata` generates correct Schema.org structure
   - Test `article_microdata` includes all required fields
   - Test `microdata_attrs` generates proper HTML attributes
   - Test error handling for missing data

2. **Trust Controller Tests** (`test/controllers/trust_controller_test.rb`):
   - Test each action renders correct template
   - Test SEO meta tags are set correctly
   - Test response status is 200 OK
   - Test page includes required structured data

3. **Routes Tests** (`test/integration/routes_test.rb`):
   - Test trust URLs resolve to correct controller actions
   - Test URL helpers generate clean URLs
   - Test routes are accessible without authentication

4. **View Tests** (`test/views/pages/home_test.rb`):
   - Test institutes section includes alt attributes
   - Test testimonials include Schema.org microdata
   - Test trust cards use h3 headings
   - Test all links use rel="follow"

### Property-Based Testing

**Framework**: Rantly (Ruby property-based testing library)

**Configuration**: Each property test runs minimum 100 iterations

**Property Tests**:

1. **Property 1: Alt text completeness** (`test/properties/institutes_alt_text_test.rb`):
   ```ruby
   # Feature: landing-page-seo-optimization, Property 1: Alt text completeness
   property_of {
     institute = generate_random_institute
     [institute]
   }.check(100) { |institute|
     rendered = render_institute_card(institute)
     doc = Nokogiri::HTML(rendered)
     img = doc.at_css('img')
     
     assert img['alt'].present?, "Alt attribute must be present"
     assert img['alt'].include?(institute[:name]), "Alt must include institute name"
     assert img['alt'].include?(institute[:location]), "Alt must include location"
   }
   ```

2. **Property 3: Review microdata completeness** (`test/properties/testimonials_microdata_test.rb`):
   ```ruby
   # Feature: landing-page-seo-optimization, Property 3: Review microdata completeness
   property_of {
     testimonial = generate_random_testimonial
     [testimonial]
   }.check(100) { |testimonial|
     rendered = render_testimonial_card(testimonial)
     doc = Nokogiri::HTML(rendered)
     review = doc.at_css('[itemtype*="Review"]')
     
     assert review.present?, "Review microdata must be present"
     assert review.at_css('[itemprop="author"]').present?, "Author must be present"
     assert review.at_css('[itemprop="reviewBody"]').present?, "Review body must be present"
     assert review.at_css('[itemprop="itemReviewed"]').present?, "Item reviewed must be present"
   }
   ```

3. **Property 7: Unique h1 per page** (`test/properties/heading_hierarchy_test.rb`):
   ```ruby
   # Feature: landing-page-seo-optimization, Property 7: Unique h1 per page
   property_of {
     page_path = generate_random_page_path
     [page_path]
   }.check(100) { |page_path|
     get page_path
     doc = Nokogiri::HTML(response.body)
     h1_count = doc.css('h1').count
     
     assert_equal 1, h1_count, "Page must have exactly one h1 heading"
   }
   ```

4. **Property 9: Image dimension optimization** (`test/properties/image_optimization_test.rb`):
   ```ruby
   # Feature: landing-page-seo-optimization, Property 9: Image dimension optimization
   property_of {
     avatar_path = generate_random_avatar_path
     [avatar_path]
   }.check(100) { |avatar_path|
     image = MiniMagick::Image.open(Rails.root.join('app', 'assets', 'images', avatar_path))
     
     assert image.width <= 128, "Avatar width must not exceed 128px"
     assert image.height <= 128, "Avatar height must not exceed 128px"
   }
   ```

### Integration Testing

**Framework**: Capybara with Minitest

**Test Scenarios**:

1. **Landing Page SEO Elements**:
   - Visit landing page
   - Verify institutes section has optimized alt text
   - Verify testimonials have Schema.org microdata
   - Verify trust cards link to clean URLs
   - Verify page has exactly one h1

2. **Trust Page Navigation**:
   - Visit landing page
   - Click "Cumplimiento normativo" card
   - Verify redirected to /confianza/cumplimiento
   - Verify page has unique h1
   - Verify page has Article structured data
   - Verify breadcrumb navigation works

3. **Image Loading Performance**:
   - Visit landing page
   - Measure time to load all images
   - Verify images below fold use lazy loading
   - Verify total page load time meets threshold

### Manual Testing Checklist

- [ ] Validate HTML with W3C validator
- [ ] Test structured data with Google Rich Results Test
- [ ] Verify meta descriptions are 80-150 characters
- [ ] Check image alt text with screen reader
- [ ] Verify clean URLs in browser address bar
- [ ] Test breadcrumb navigation on trust pages
- [ ] Verify heading hierarchy with browser dev tools
- [ ] Check page load performance with Lighthouse
- [ ] Verify lazy loading works on slow connection
- [ ] Test responsive behavior on mobile devices

## Implementation Notes

### Image Optimization Strategy

1. **Institute Logos**:
   - Serve in WebP format with PNG fallback
   - Maximum dimensions: 200×200 pixels
   - Compress with quality 85
   - Include width/height attributes to prevent layout shift

2. **Testimonial Avatars**:
   - Resize to exactly 128×128 pixels
   - Serve in WebP format with PNG fallback
   - Compress with quality 80
   - Use CSS border-radius for circular display

3. **Lazy Loading**:
   - Add `loading="lazy"` attribute to images below fold
   - Use Intersection Observer API for progressive loading
   - Provide low-quality placeholder for better UX

### Translation Key Structure

```yaml
# config/locales/es.yml
es:
  landing:
    institutes:
      seo_title: "Institutos con planes de estudio disponibles"
      jaime_cerron:
        name: "I.E.S.T.P. Jaime Cerrón Palomino"
        location: "Chongos Bajo, Chupaca"
        alt_text: "Logo del Instituto de Educación Superior Tecnológico Público Jaime Cerrón Palomino – Chongos Bajo, Chupaca"
        card_heading: "Instituto Jaime Cerrón Palomino – Planificación con Aurora16"
    
    testimonials:
      avatar_alt: "Foto del docente que brinda el testimonio"
      testimonial1:
        author: "Prof. María González"
        quote: "Aurora16 ha transformado mi manera de planificar..."
        role: "Docente de Producción Agropecuaria"
    
    trust:
      cumplimiento:
        title: "Cumplimiento normativo"
        seo_title: "Cumplimiento Normativo - Aurora16"
        meta_description: "Conoce cómo Aurora16 garantiza el cumplimiento de normativas educativas peruanas en la planificación curricular."
        h1: "Cumplimiento Normativo en Aurora16"
```

### Performance Considerations

1. **Minimize HTTP Requests**:
   - Combine multiple small images into sprite sheets where appropriate
   - Use CSS for simple icons instead of image files
   - Implement HTTP/2 server push for critical assets

2. **Caching Strategy**:
   - Set long cache headers for static images (1 year)
   - Use asset fingerprinting for cache busting
   - Implement CDN for image delivery in production

3. **Database Queries**:
   - Cache institute and testimonial data in memory
   - Use fragment caching for static sections
   - Minimize database queries on landing page load

### Accessibility Compliance

1. **WCAG 2.1 AA Standards**:
   - All images have descriptive alt text
   - Heading hierarchy is logical and sequential
   - Links have descriptive text or aria-labels
   - Color contrast meets minimum ratios

2. **Screen Reader Support**:
   - Schema.org microdata enhances semantic meaning
   - ARIA labels for interactive elements
   - Skip navigation links for keyboard users
   - Focus indicators visible on all interactive elements

3. **Keyboard Navigation**:
   - All links and buttons accessible via Tab key
   - Logical tab order follows visual layout
   - Enter/Space activate links and buttons
   - Escape closes modals and overlays

## Deployment Considerations

### Pre-Deployment Checklist

- [ ] Run all unit tests and property tests
- [ ] Validate HTML with W3C validator
- [ ] Test structured data with Google Rich Results Test
- [ ] Verify all translation keys exist in es.yml
- [ ] Optimize and compress all new images
- [ ] Test on staging environment
- [ ] Verify clean URLs work correctly
- [ ] Check page load performance with Lighthouse
- [ ] Test responsive behavior on multiple devices
- [ ] Verify breadcrumb navigation works

### Rollback Plan

If issues arise after deployment:

1. **Immediate Rollback**:
   - Revert to previous Git commit
   - Deploy previous version via Kamal
   - Verify landing page loads correctly

2. **Partial Rollback**:
   - Disable new trust pages via feature flag
   - Revert landing page changes only
   - Keep SEO helper improvements

3. **Monitoring**:
   - Monitor error logs for 404s on trust pages
   - Track page load performance metrics
   - Monitor search console for indexing issues

### Post-Deployment Monitoring

1. **SEO Metrics**:
   - Submit updated sitemap to Google Search Console
   - Monitor indexing status of new trust pages
   - Track organic search traffic changes
   - Monitor rich results appearance in SERPs

2. **Performance Metrics**:
   - Track page load time with New Relic/Datadog
   - Monitor image loading performance
   - Track Core Web Vitals (LCP, FID, CLS)
   - Monitor server response times

3. **Error Monitoring**:
   - Track 404 errors on trust pages
   - Monitor missing translation key warnings
   - Track missing image asset warnings
   - Monitor structured data validation errors
