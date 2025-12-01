# frozen_string_literal: true

require "test_helper"

class SeoFeaturesTest < ActionDispatch::IntegrationTest
  # Test landing page institutes section has optimized alt text
  test "landing page institutes section has optimized alt text" do
    get root_path
    assert_response :success

    # Parse the HTML response
    doc = Nokogiri::HTML(response.body)
    
    # Find the institutes section
    institutes_section = doc.at_css('#institutes')
    assert institutes_section, "Institutes section should exist"

    # Find all institute images
    institute_images = institutes_section.css('img')
    assert institute_images.any?, "Institute section should have images"

    # Verify each image has descriptive alt text
    institute_images.each do |img|
      alt_text = img['alt']
      assert alt_text.present?, "Institute image should have alt attribute"
      assert alt_text.include?('Logo'), "Alt text should include 'Logo'"
      # Alt text should follow format: "Logo del [nombre] – [ubicación]"
      assert alt_text.length > 20, "Alt text should be descriptive (more than 20 chars)"
    end
  end

  # Test landing page testimonials have Schema.org microdata
  test "landing page testimonials have Schema.org microdata" do
    get root_path
    assert_response :success

    doc = Nokogiri::HTML(response.body)
    
    # Find the testimonials section
    testimonials_section = doc.at_css('#testimonials')
    assert testimonials_section, "Testimonials section should exist"

    # Find all testimonial articles with Review microdata
    testimonial_reviews = testimonials_section.css('[itemtype*="Review"]')
    assert testimonial_reviews.any?, "Testimonials should have Review microdata"

    # Verify each testimonial has required Schema.org properties
    testimonial_reviews.each do |review|
      # Check for author
      author = review.at_css('[itemprop="author"]')
      assert author, "Testimonial should have author with itemprop"
      assert author.text.present?, "Author should have text content"

      # Check for reviewBody
      review_body = review.at_css('[itemprop="reviewBody"]')
      assert review_body, "Testimonial should have reviewBody with itemprop"
      assert review_body.text.present?, "Review body should have text content"

      # Check for itemReviewed
      item_reviewed = review.at_css('[itemprop="itemReviewed"]')
      assert item_reviewed, "Testimonial should have itemReviewed"
      assert_equal "Aurora16", item_reviewed['content'], "Item reviewed should be Aurora16"
    end
  end

  # Test landing page trust cards link to clean URLs
  test "landing page trust cards link to clean URLs" do
    get root_path
    assert_response :success

    doc = Nokogiri::HTML(response.body)
    
    # Find the trust section
    trust_section = doc.at_css('#trust')
    assert trust_section, "Trust section should exist"

    # Find all links in trust section
    trust_links = trust_section.css('a[href*="confianza"]')
    assert trust_links.any?, "Trust section should have links to trust pages"

    # Verify clean URL structure
    expected_urls = [
      '/confianza/cumplimiento',
      '/confianza/gobernanza',
      '/confianza/acreditacion'
    ]

    trust_links.each do |link|
      href = link['href']
      assert expected_urls.any? { |url| href.include?(url) },
             "Trust link should use clean URL format: #{href}"
      
      # Verify rel="follow" attribute
      assert_equal "follow", link['rel'], "Trust links should have rel='follow'"
    end
  end

  # Test trust detail pages have unique h1 headings
  test "trust detail pages have unique h1 headings" do
    trust_pages = [
      { path: trust_cumplimiento_path, key: 'trust.cumplimiento.h1' },
      { path: trust_gobernanza_path, key: 'trust.gobernanza.h1' },
      { path: trust_acreditacion_path, key: 'trust.acreditacion.h1' }
    ]

    h1_texts = []

    trust_pages.each do |page|
      get page[:path]
      assert_response :success

      doc = Nokogiri::HTML(response.body)
      
      # Find all h1 elements
      h1_elements = doc.css('h1')
      assert_equal 1, h1_elements.count, "Page should have exactly one h1 heading"

      # Get h1 text
      h1_text = h1_elements.first.text.strip
      assert h1_text.present?, "H1 should have text content"
      
      # Verify h1 matches expected translation
      expected_h1 = I18n.t(page[:key])
      assert_equal expected_h1, h1_text, "H1 should match translation key"

      # Store h1 text to check uniqueness
      h1_texts << h1_text
    end

    # Verify all h1 texts are unique
    assert_equal h1_texts.uniq.count, h1_texts.count, "All trust pages should have unique h1 headings"
  end

  # Test trust detail pages have Article structured data
  test "trust detail pages have Article structured data" do
    trust_pages = [
      trust_cumplimiento_path,
      trust_gobernanza_path,
      trust_acreditacion_path
    ]

    trust_pages.each do |page_path|
      get page_path
      assert_response :success

      doc = Nokogiri::HTML(response.body)
      
      # Find JSON-LD script tags
      json_ld_scripts = doc.css('script[type="application/ld+json"]')
      assert json_ld_scripts.any?, "Page should have JSON-LD structured data"

      # Parse and verify Article structured data
      article_found = false
      json_ld_scripts.each do |script|
        begin
          data = JSON.parse(script.text)
          
          if data['@type'] == 'Article'
            article_found = true
            
            # Verify required Article fields
            assert data['headline'].present?, "Article should have headline"
            assert data['description'].present?, "Article should have description"
            assert data['author'].present?, "Article should have author"
            assert data['publisher'].present?, "Article should have publisher"
            
            # Verify author is Organization
            assert_equal 'Organization', data['author']['@type'], "Author should be Organization"
            assert data['author']['name'].present?, "Author should have name"
            
            # Verify publisher has logo
            assert_equal 'Organization', data['publisher']['@type'], "Publisher should be Organization"
            assert data['publisher']['name'].present?, "Publisher should have name"
            assert data['publisher']['logo'].present?, "Publisher should have logo"
            assert_equal 'ImageObject', data['publisher']['logo']['@type'], "Logo should be ImageObject"
          end
        rescue JSON::ParserError
          # Skip invalid JSON
        end
      end

      assert article_found, "Page should have Article structured data"
    end
  end

  # Test breadcrumb navigation works on trust pages
  test "breadcrumb navigation works on trust pages" do
    trust_pages = [
      { path: trust_cumplimiento_path, title: 'Cumplimiento' },
      { path: trust_gobernanza_path, title: 'Gobernanza' },
      { path: trust_acreditacion_path, title: 'Acreditación' }
    ]

    trust_pages.each do |page|
      get page[:path]
      assert_response :success

      doc = Nokogiri::HTML(response.body)
      
      # Find breadcrumb navigation
      breadcrumb = doc.at_css('nav[aria-label*="readcrumb"], nav[aria-label*="Navegación"], ol[itemtype*="BreadcrumbList"]')
      
      if breadcrumb
        # Verify breadcrumb has links
        breadcrumb_links = breadcrumb.css('a')
        assert breadcrumb_links.any?, "Breadcrumb should have links"
        
        # Verify home link exists
        home_link = breadcrumb_links.find { |link| link['href'] == '/' || link['href'].include?('root') }
        assert home_link, "Breadcrumb should have home link"
        
        # Check for BreadcrumbList structured data
        if breadcrumb['itemtype']&.include?('BreadcrumbList')
          list_items = breadcrumb.css('[itemtype*="ListItem"]')
          assert list_items.any?, "BreadcrumbList should have ListItem elements"
        end
      end
    end
  end

  # Test image lazy loading works correctly
  test "image lazy loading works correctly" do
    get root_path
    assert_response :success

    doc = Nokogiri::HTML(response.body)
    
    # Find images in institutes section (below the fold)
    institutes_section = doc.at_css('#institutes')
    if institutes_section
      institute_images = institutes_section.css('img')
      
      institute_images.each do |img|
        # Verify lazy loading attribute
        assert_equal 'lazy', img['loading'], "Institute images should have loading='lazy'"
        
        # Verify width and height attributes to prevent layout shift
        assert img['width'].present?, "Image should have width attribute"
        assert img['height'].present?, "Image should have height attribute"
      end
    end

    # Find images in testimonials section (below the fold)
    testimonials_section = doc.at_css('#testimonials')
    if testimonials_section
      testimonial_images = testimonials_section.css('img')
      
      testimonial_images.each do |img|
        # Verify lazy loading attribute
        assert_equal 'lazy', img['loading'], "Testimonial images should have loading='lazy'"
        
        # Verify width and height attributes
        assert img['width'].present?, "Image should have width attribute"
        assert img['height'].present?, "Image should have height attribute"
        
        # Verify testimonial avatars are 128x128
        assert_equal '128', img['width'], "Testimonial avatar should be 128px wide"
        assert_equal '128', img['height'], "Testimonial avatar should be 128px tall"
      end
    end

    # Verify hero section images do NOT have lazy loading (above the fold)
    hero_section = doc.at_css('#hero')
    if hero_section
      hero_images = hero_section.css('img')
      hero_images.each do |img|
        # Hero images should not be lazy loaded
        assert_not_equal 'lazy', img['loading'], "Hero images should not be lazy loaded"
      end
    end
  end

  # Test trust cards use h3 heading tags
  test "trust cards use h3 heading tags with optimized text" do
    get root_path
    assert_response :success

    doc = Nokogiri::HTML(response.body)
    
    # Find the trust section
    trust_section = doc.at_css('#trust')
    assert trust_section, "Trust section should exist"

    # Find all h3 headings in trust cards
    trust_headings = trust_section.css('h3')
    assert trust_headings.any?, "Trust section should have h3 headings"

    # Expected heading texts
    expected_headings = [
      I18n.t('landing.trust.items.compliance.title'),
      I18n.t('landing.trust.items.governance.title'),
      I18n.t('landing.trust.items.accreditation.title')
    ]

    # Verify each heading matches expected text
    trust_headings.each do |heading|
      heading_text = heading.text.strip
      assert expected_headings.include?(heading_text),
             "Trust card heading should match expected text: #{heading_text}"
    end
  end

  # Test institutes section uses h3 heading tags
  test "institutes section uses h3 heading tags with optimized text" do
    get root_path
    assert_response :success

    doc = Nokogiri::HTML(response.body)
    
    # Find the institutes section
    institutes_section = doc.at_css('#institutes')
    assert institutes_section, "Institutes section should exist"

    # Find all h3 headings in institute cards
    institute_headings = institutes_section.css('h3')
    assert institute_headings.any?, "Institutes section should have h3 headings"

    # Verify each heading has optimized text
    institute_headings.each do |heading|
      heading_text = heading.text.strip
      assert heading_text.present?, "Institute heading should have text"
      # Heading should follow pattern: "[Nombre] – Planificación con Aurora16"
      assert heading_text.include?('Aurora16'), "Institute heading should mention Aurora16"
    end
  end
end
