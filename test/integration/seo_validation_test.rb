# frozen_string_literal: true

require "test_helper"

class SEOValidationTest < ActionDispatch::IntegrationTest
  # Test meta description lengths (Requirements 3.4)
  test "landing page meta description is between 80-150 characters" do
    get root_path
    assert_response :success

    doc = Nokogiri::HTML(response.body)
    meta_desc = doc.at_css('meta[name="description"]')
    
    assert meta_desc, "Meta description tag should be present"
    
    content = meta_desc["content"]
    length = content.length
    
    assert length >= 80, "Meta description too short: #{length} characters (minimum 80)"
    assert length <= 150, "Meta description too long: #{length} characters (maximum 150)"
  end

  test "cumplimiento page meta description is between 80-150 characters" do
    get trust_cumplimiento_path
    assert_response :success

    doc = Nokogiri::HTML(response.body)
    meta_desc = doc.at_css('meta[name="description"]')
    
    assert meta_desc, "Meta description tag should be present"
    
    content = meta_desc["content"]
    length = content.length
    
    assert length >= 80, "Meta description too short: #{length} characters (minimum 80)"
    assert length <= 150, "Meta description too long: #{length} characters (maximum 150)"
  end

  test "gobernanza page meta description is between 80-150 characters" do
    get trust_gobernanza_path
    assert_response :success

    doc = Nokogiri::HTML(response.body)
    meta_desc = doc.at_css('meta[name="description"]')
    
    assert meta_desc, "Meta description tag should be present"
    
    content = meta_desc["content"]
    length = content.length
    
    assert length >= 80, "Meta description too short: #{length} characters (minimum 80)"
    assert length <= 150, "Meta description too long: #{length} characters (maximum 150)"
  end

  test "acreditacion page meta description is between 80-150 characters" do
    get trust_acreditacion_path
    assert_response :success

    doc = Nokogiri::HTML(response.body)
    meta_desc = doc.at_css('meta[name="description"]')
    
    assert meta_desc, "Meta description tag should be present"
    
    content = meta_desc["content"]
    length = content.length
    
    assert length >= 80, "Meta description too short: #{length} characters (minimum 80)"
    assert length <= 150, "Meta description too long: #{length} characters (maximum 150)"
  end

  # Test heading hierarchy (Requirements 4.1, 4.2, 4.3)
  test "landing page has exactly one h1 heading" do
    get root_path
    assert_response :success

    doc = Nokogiri::HTML(response.body)
    h1_tags = doc.css("h1")
    
    assert_equal 1, h1_tags.length, "Page should have exactly one h1 heading, found #{h1_tags.length}"
  end

  test "cumplimiento page has exactly one h1 heading" do
    get trust_cumplimiento_path
    assert_response :success

    doc = Nokogiri::HTML(response.body)
    h1_tags = doc.css("h1")
    
    assert_equal 1, h1_tags.length, "Page should have exactly one h1 heading, found #{h1_tags.length}"
  end

  test "gobernanza page has exactly one h1 heading" do
    get trust_gobernanza_path
    assert_response :success

    doc = Nokogiri::HTML(response.body)
    h1_tags = doc.css("h1")
    
    assert_equal 1, h1_tags.length, "Page should have exactly one h1 heading, found #{h1_tags.length}"
  end

  test "acreditacion page has exactly one h1 heading" do
    get trust_acreditacion_path
    assert_response :success

    doc = Nokogiri::HTML(response.body)
    h1_tags = doc.css("h1")
    
    assert_equal 1, h1_tags.length, "Page should have exactly one h1 heading, found #{h1_tags.length}"
  end

  test "landing page has proper heading hierarchy without skips" do
    get root_path
    assert_response :success

    doc = Nokogiri::HTML(response.body)
    headings = doc.css("h1, h2, h3, h4, h5, h6")
    
    previous_level = 0
    headings.each do |heading|
      level = heading.name[1].to_i
      
      # Allow going back to any level, but not skipping forward
      if level > previous_level
        assert level <= previous_level + 1, 
          "Heading hierarchy skip detected: h#{previous_level} to h#{level}"
      end
      
      previous_level = level
    end
  end

  # Test structured data validity (Requirements 3.4)
  test "landing page has valid JSON-LD structured data" do
    get root_path
    assert_response :success

    doc = Nokogiri::HTML(response.body)
    scripts = doc.css('script[type="application/ld+json"]')
    
    assert scripts.any?, "Page should have structured data"
    
    scripts.each do |script|
      begin
        JSON.parse(script.content)
      rescue JSON::ParserError => e
        flunk "JSON-LD should be valid JSON: #{e.message}"
      end
    end
  end

  test "trust pages have valid Article structured data" do
    [trust_cumplimiento_path, trust_gobernanza_path, trust_acreditacion_path].each do |path|
      get path
      assert_response :success

      doc = Nokogiri::HTML(response.body)
      scripts = doc.css('script[type="application/ld+json"]')
      
      article_found = false
      scripts.each do |script|
        data = JSON.parse(script.content)
        if data["@type"] == "Article"
          article_found = true
          
          # Verify required Article fields
          assert data["headline"].present?, "Article should have headline"
          assert data["description"].present?, "Article should have description"
          assert data["author"].present?, "Article should have author"
          assert data["publisher"].present?, "Article should have publisher"
        end
      end
      
      assert article_found, "Page should have Article structured data"
    end
  end

  # Test image optimization (Requirements 5.5)
  test "all images have alt attributes" do
    get root_path
    assert_response :success

    doc = Nokogiri::HTML(response.body)
    images = doc.css("img")
    
    images.each_with_index do |img, index|
      assert img["alt"].present?, "Image #{index + 1} should have alt attribute"
    end
  end

  test "images have width and height attributes to prevent layout shift" do
    get root_path
    assert_response :success

    doc = Nokogiri::HTML(response.body)
    images = doc.css("img")
    
    # Allow some images without dimensions (like logos in navigation)
    # but most content images should have them
    images_with_dimensions = images.select { |img| img["width"] && img["height"] }
    
    # At least 80% of images should have dimensions
    percentage = (images_with_dimensions.length.to_f / images.length * 100).round
    assert percentage >= 80, 
      "At least 80% of images should have width/height attributes, found #{percentage}%"
  end

  test "below-fold images use lazy loading" do
    get root_path
    assert_response :success

    doc = Nokogiri::HTML(response.body)
    
    # Check testimonial and institute images (typically below fold)
    testimonial_images = doc.css('.testimonials img, [data-testimonial] img')
    institute_images = doc.css('.institutes img, [data-institute] img')
    
    below_fold_images = testimonial_images + institute_images
    
    if below_fold_images.any?
      lazy_loaded = below_fold_images.select { |img| img["loading"] == "lazy" }
      percentage = (lazy_loaded.length.to_f / below_fold_images.length * 100).round
      
      assert percentage >= 80, 
        "At least 80% of below-fold images should use lazy loading, found #{percentage}%"
    end
  end

  # Test clean URL structure (Requirements 3.4)
  test "trust pages use clean URL structure" do
    # Test that routes are accessible
    get "/confianza/cumplimiento"
    assert_response :success
    
    get "/confianza/gobernanza"
    assert_response :success
    
    get "/confianza/acreditacion"
    assert_response :success
  end

  test "trust links use rel=follow attribute" do
    get root_path
    assert_response :success

    doc = Nokogiri::HTML(response.body)
    trust_links = doc.css('a[href*="/confianza/"]')
    
    assert trust_links.any?, "Page should have links to trust pages"
    
    trust_links.each do |link|
      rel = link["rel"]
      # Either has rel="follow" or no rel attribute (default is follow)
      assert rel.nil? || rel.include?("follow"), 
        "Trust link should have rel='follow' or no rel attribute"
    end
  end
end
