# Implementation Plan

- [x] 1. Set up i18n translations for SEO content
  - Create translation keys in config/locales/es.yml for all SEO-optimized content
  - Add institute data (names, locations, alt texts, card headings)
  - Add testimonial data (authors, quotes, roles, avatar alt text)
  - Add trust pillar data (titles, descriptions, SEO titles, meta descriptions, h1 headings)
  - Add content sections for trust detail pages with h2/h3 hierarchy
  - _Requirements: 7.1, 7.2, 7.3, 7.4, 7.5_

- [x] 2. Enhance SEO helper with Schema.org methods
  - [x] 2.1 Implement review_microdata method in app/helpers/seo_helper.rb
    - Accept parameters: author, review_body, item_reviewed, image (optional)
    - Generate Schema.org Review JSON-LD structure
    - Include Person author with name
    - Include Product itemReviewed with name
    - Return compact hash without nil values
    - _Requirements: 2.1, 2.2, 2.3_

  - [x] 2.2 Implement article_microdata method in app/helpers/seo_helper.rb
    - Accept parameters: headline, description, author, publisher_name, publisher_logo, date_published, date_modified
    - Generate Schema.org Article JSON-LD structure
    - Include Organization author and publisher
    - Include ImageObject for publisher logo
    - Use current timestamp for dates if not providedq
    - Return compact hash without nil values
    - _Requirements: 3.5_

  - [x] 2.3 Implement microdata_attrs helper method
    - Accept parameters: itemtype, itemprop (optional)
    - Generate HTML attributes hash with itemscope and itemtype
    - Include itemprop if provided
    - Return hash suitable for Rails tag helpers
    - _Requirements: 2.1, 2.2, 2.3_

  - [x] 2.4 Write property test for review_microdata
    - **Property 3: Review microdata completeness**
    - **Validates: Requirements 2.1, 2.2, 2.3**

  - [x] 2.5 Write property test for article_microdata
    - **Property 8: Article structured data completeness**
    - **Validates: Requirements 3.5**

- [x] 3. Create Trust controller and routes
  - [x] 3.1 Create app/controllers/trust_controller.rb
    - Inherit from ApplicationController
    - Implement cumplimiento action with SEO meta tags
    - Implement gobernanza action with SEO meta tags
    - Implement acreditacion action with SEO meta tags
    - Set @page_data instance variable with title, description, url
    - _Requirements: 6.1, 6.2, 6.3, 6.4_

  - [x] 3.2 Add trust routes to config/routes.rb
    - Create scope :confianza with as: :trust
    - Add get 'cumplimiento' route to trust#cumplimiento
    - Add get 'gobernanza' route to trust#gobernanza
    - Add get 'acreditacion' route to trust#acreditacion
    - Ensure routes generate clean URLs
    - _Requirements: 3.2, 6.1, 6.2, 6.3_

  - [x] 3.3 Write unit tests for TrustController
    - Test each action renders correct template
    - Test SEO meta tags are set correctly
    - Test response status is 200 OK
    - _Requirements: 6.1, 6.2, 6.3_

  - [x] 3.4 Write property test for clean URL structure
    - **Property 5: Clean URL structure**
    - **Validates: Requirements 3.2**

- [x] 4. Update landing page institutes section
  - [x] 4.1 Update institutes section in app/views/pages/home.html.erb
    - Replace placeholder institute logos with actual data from i18n
    - Add descriptive alt attributes using translation keys
    - Wrap each institute in semantic article tag
    - Add h3 heading tags with optimized text from i18n
    - Include width and height attributes on img tags
    - Serve images in WebP format with PNG fallback
    - _Requirements: 1.1, 1.2, 1.4, 1.5_

  - [x] 4.2 Optimize institute logo images
    - Resize logos to maximum 200×200 pixels
    - Convert to WebP format with quality 85
    - Keep PNG versions as fallback
    - Place optimized images in app/assets/images/institutes/
    - _Requirements: 1.3, 5.1_

  - [x] 4.3 Write property test for alt text completeness
    - **Property 1: Alt text completeness**
    - **Validates: Requirements 1.1**

  - [x] 4.4 Write property test for heading optimization
    - **Property 2: Heading optimization**
    - **Validates: Requirements 1.2**

- [x] 5. Update landing page testimonials section
  - [x] 5.1 Update testimonials section in app/views/pages/home.html.erb
    - Add Schema.org Review microdata using microdata_attrs helper
    - Add itemprop="author" to author name elements
    - Add itemprop="reviewBody" to quote blockquote elements
    - Add itemprop="itemReviewed" with content "Aurora16"
    - Add descriptive alt text to avatar images from i18n
    - Include width="128" height="128" on avatar img tags
    - _Requirements: 2.1, 2.2, 2.3, 2.4_

  - [x] 5.2 Optimize testimonial avatar images
    - Resize avatars to exactly 128×128 pixels
    - Convert to WebP format with quality 80
    - Keep PNG versions as fallback
    - Place optimized images in app/assets/images/testimonials/
    - _Requirements: 2.5, 5.2_

  - [x] 5.3 Write property test for avatar alt text
    - **Property 4: Avatar alt text**
    - **Validates: Requirements 2.4**

  - [x] 5.4 Write property test for image dimension optimization
    - **Property 9: Image dimension optimization**
    - **Validates: Requirements 2.5, 5.2**

- [x] 6. Update landing page trust section
  - [x] 6.1 Update trust section in app/views/pages/home.html.erb
    - Update card titles to use h3 tags with optimized text from i18n
    - Update "Leer más" links to use clean URLs (trust_cumplimiento_path, etc.)
    - Add rel="follow" attribute to all trust section links
    - Ensure semantic article tags wrap each trust card
    - _Requirements: 3.1, 3.2, 3.7_

  - [x] 6.2 Write property test for trust card heading tags
    - **Property 6: Trust card heading tags**
    - **Validates: Requirements 3.1**

- [x] 7. Create trust detail page views
  - [x] 7.1 Create app/views/trust/cumplimiento.html.erb
    - Add unique h1 heading from i18n
    - Add Schema.org Article structured data using article_microdata helper
    - Structure content with h2 headings for main sections
    - Structure subsections with h3 headings
    - Include breadcrumb navigation
    - Add internal meta description
    - _Requirements: 3.3, 3.4, 3.5, 3.6, 6.1, 6.5_

  - [x] 7.2 Create app/views/trust/gobernanza.html.erb
    - Add unique h1 heading from i18n
    - Add Schema.org Article structured data using article_microdata helper
    - Structure content with h2 headings for main sections
    - Structure subsections with h3 headings
    - Include breadcrumb navigation
    - Add internal meta description
    - _Requirements: 3.3, 3.4, 3.5, 3.6, 6.2, 6.5_

  - [x] 7.3 Create app/views/trust/acreditacion.html.erb
    - Add unique h1 heading from i18n
    - Add Schema.org Article structured data using article_microdata helper
    - Structure content with h2 headings for main sections
    - Structure subsections with h3 headings
    - Include breadcrumb navigation
    - Add internal meta description
    - _Requirements: 3.3, 3.4, 3.5, 3.6, 6.3, 6.5_

  - [x] 7.4 Write property test for unique h1 per page
    - **Property 7: Unique h1 per page**
    - **Validates: Requirements 4.1**

- [x] 8. Implement image lazy loading
  - [x] 8.1 Add lazy loading to images below the fold
    - Add loading="lazy" attribute to institute logos
    - Add loading="lazy" attribute to testimonial avatars
    - Add loading="lazy" attribute to images in trust detail pages
    - Ensure images above the fold do not use lazy loading
    - _Requirements: 5.4_

  - [x] 8.2 Add width and height attributes to prevent layout shift
    - Add width and height to all institute logo img tags
    - Add width and height to all testimonial avatar img tags
    - Add width and height to all images in trust detail pages
    - _Requirements: 5.3_

- [x] 9. Enhance breadcrumb component for trust pages
  - [x] 9.1 Update app/views/shared/_breadcrumbs.html.erb
    - Add support for trust pages with proper hierarchy
    - Add Schema.org BreadcrumbList structured data
    - Include itemListElement for each breadcrumb level
    - Ensure breadcrumbs are accessible with proper ARIA labels
    - _Requirements: 6.5_

- [x] 10. Add error handling for missing translations and assets
  - [x] 10.1 Implement safe_translate helper method
    - Wrap I18n.t with exception handling
    - Log warning for missing translation keys
    - Return placeholder text in development mode
    - Raise exception in test environment
    - _Requirements: 7.1, 7.2_

  - [x] 10.2 Implement safe_image_tag helper method
    - Check if asset exists before rendering
    - Serve placeholder image if asset not found
    - Log warning for missing assets
    - Include descriptive alt text for placeholders
    - _Requirements: 1.3, 2.5_

  - [x] 10.3 Write unit tests for error handling
    - Test safe_translate with missing keys
    - Test safe_image_tag with missing assets
    - Test structured data validation

- [x] 11. Checkpoint - Ensure all tests pass
  - Ensure all tests pass, ask the user if questions arise.

- [x] 12. Write integration tests for SEO features
  - Test landing page institutes section has optimized alt text
  - Test landing page testimonials have Schema.org microdata
  - Test landing page trust cards link to clean URLs
  - Test trust detail pages have unique h1 headings
  - Test trust detail pages have Article structured data
  - Test breadcrumb navigation works on trust pages
  - Test image lazy loading works correctly
  - _Requirements: 1.1, 1.2, 2.1, 2.2, 2.3, 3.1, 3.2, 3.3, 3.5_

- [x] 13. Validate HTML and structured data
  - Validate HTML with W3C validator
  - Test structured data with Google Rich Results Test
  - Verify meta descriptions are 80-150 characters
  - Check heading hierarchy with browser dev tools
  - Test page load performance with Lighthouse
  - _Requirements: 3.4, 4.1, 4.2, 4.3, 5.5_

- [x] 14. Write property test for translation key existence
  - **Property 10: Translation key existence**
  - **Validates: Requirements 7.1, 7.2**

- [x] 15. Final checkpoint - Verify all requirements
  - Ensure all tests pass, ask the user if questions arise.
