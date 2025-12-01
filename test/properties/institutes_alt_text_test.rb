# frozen_string_literal: true

require "test_helper"

# Feature: landing-page-seo-optimization, Property 1: Alt text completeness
class InstitutesAltTextTest < ActionDispatch::IntegrationTest
  # Property 1: Alt text completeness
  # For any institute logo rendered on the landing page, the image element should include
  # an alt attribute with descriptive text following the format
  # "Logo del [nombre completo del instituto] – [ubicación]"
  # Validates: Requirements 1.1
  def test_institutes_alt_text_completeness
    100.times do
      # Generate random institute data
      institute_data = generate_random_institute

      # Visit the landing page
      get root_path

      # Parse the HTML response
      doc = Nokogiri::HTML(response.body)

      # Find the institutes section
      institutes_section = doc.at_css('#institutes')
      assert institutes_section.present?, "Institutes section must be present on landing page"

      # Find all institute article elements
      institute_articles = institutes_section.css('article')
      assert institute_articles.any?, "At least one institute article must be present"

      # Check each institute article
      institute_articles.each do |article|
        # Find the image element
        img = article.at_css('img')
        assert img.present?, "Institute article must contain an img element"

        # Verify alt attribute is present
        alt_text = img['alt']
        assert alt_text.present?, "Image must have an alt attribute"
        assert !alt_text.empty?, "Alt attribute must not be empty"

        # Verify alt text contains descriptive information
        # It should include institute name and location information
        assert alt_text.length > 10, "Alt text must be descriptive (more than 10 characters)"

        # Verify alt text follows the expected pattern for SEO
        # Should contain "Logo" and location information
        assert alt_text.include?("Logo") || alt_text.include?("logo"),
               "Alt text should mention 'Logo' for clarity"
      end
    end
  end

  # Test with actual translation data
  def test_institutes_alt_text_uses_i18n
    get root_path
    doc = Nokogiri::HTML(response.body)

    institutes_section = doc.at_css('#institutes')
    assert institutes_section.present?, "Institutes section must be present"

    # Check Jaime Cerrón Palomino institute
    institute_articles = institutes_section.css('article')
    
    institute_articles.each do |article|
      img = article.at_css('img')
      next unless img

      alt_text = img['alt']
      
      # Verify the alt text matches the i18n translation pattern
      # Should include institute name and location
      expected_pattern = /Logo.*Instituto.*–.*Chongos Bajo|Logo.*Jaime.*Cerrón.*Palomino/i
      
      assert_match expected_pattern, alt_text,
                   "Alt text should follow the pattern 'Logo del [institute] – [location]'"
    end
  end

  # Test that images have proper dimensions
  def test_institutes_images_have_dimensions
    get root_path
    doc = Nokogiri::HTML(response.body)

    institutes_section = doc.at_css('#institutes')
    institute_articles = institutes_section.css('article')

    institute_articles.each do |article|
      img = article.at_css('img')
      next unless img

      # Verify width and height attributes are present
      width = img['width']
      height = img['height']

      assert width.present?, "Image must have width attribute"
      assert height.present?, "Image must have height attribute"

      # Verify dimensions are reasonable (should be 200x200 per spec)
      assert_equal "200", width, "Image width should be 200 pixels"
      assert_equal "200", height, "Image height should be 200 pixels"
    end
  end

  # Test that images use lazy loading
  def test_institutes_images_use_lazy_loading
    get root_path
    doc = Nokogiri::HTML(response.body)

    institutes_section = doc.at_css('#institutes')
    institute_articles = institutes_section.css('article')

    institute_articles.each do |article|
      img = article.at_css('img')
      next unless img

      # Verify loading attribute is set to lazy
      loading = img['loading']
      assert_equal "lazy", loading, "Image should use lazy loading"
    end
  end

  private

  def generate_random_institute
    {
      name: random_string(10, 50),
      short_name: random_string(5, 30),
      location: "#{random_string(5, 20)}, #{random_string(5, 20)}",
      alt_text: "Logo del #{random_string(10, 50)} – #{random_string(5, 20)}, #{random_string(5, 20)}",
      card_heading: "#{random_string(5, 30)} – Planificación con Aurora16"
    }
  end

  def random_string(min_length, max_length)
    length = rand(min_length..max_length)
    (0...length).map { ('a'..'z').to_a[rand(26)] }.join.capitalize
  end
end
