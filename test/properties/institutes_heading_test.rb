# frozen_string_literal: true

require "test_helper"

# Feature: landing-page-seo-optimization, Property 2: Heading optimization
class InstitutesHeadingTest < ActionDispatch::IntegrationTest
  # Property 2: Heading optimization
  # For any institute card rendered on the landing page, the card should contain
  # an h3 heading element with text following the pattern
  # "[Nombre del Instituto] – Planificación con Aurora16"
  # Validates: Requirements 1.2
  def test_institutes_heading_optimization
    100.times do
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
        # Find the h3 heading element
        h3 = article.at_css('h3')
        assert h3.present?, "Institute article must contain an h3 heading element"

        # Verify heading text is present and not empty
        heading_text = h3.text.strip
        assert heading_text.present?, "H3 heading must have text content"
        assert !heading_text.empty?, "H3 heading text must not be empty"

        # Verify heading follows the expected pattern for SEO
        # Should include institute name and "Planificación con Aurora16"
        assert heading_text.length > 10, "Heading text must be descriptive (more than 10 characters)"
        
        # Verify the heading contains key SEO elements
        assert heading_text.include?("Planificación") || heading_text.include?("planificación"),
               "Heading should mention 'Planificación' for SEO clarity"
        
        assert heading_text.include?("Aurora16"),
               "Heading should mention 'Aurora16' for brand association"
      end
    end
  end

  # Test with actual translation data
  def test_institutes_heading_uses_i18n
    get root_path
    doc = Nokogiri::HTML(response.body)

    institutes_section = doc.at_css('#institutes')
    assert institutes_section.present?, "Institutes section must be present"

    # Check Jaime Cerrón Palomino institute
    institute_articles = institutes_section.css('article')
    
    institute_articles.each do |article|
      h3 = article.at_css('h3')
      next unless h3

      heading_text = h3.text.strip
      
      # Verify the heading matches the i18n translation pattern
      # Should follow: "[Institute Name] – Planificación con Aurora16"
      expected_pattern = /.*–\s*Planificación\s+con\s+Aurora16/i
      
      assert_match expected_pattern, heading_text,
                   "Heading should follow the pattern '[Institute] – Planificación con Aurora16'"
      
      # Verify it contains the institute name
      assert heading_text.include?("Jaime") || heading_text.include?("Cerrón") || heading_text.include?("Instituto"),
             "Heading should include the institute name"
    end
  end

  # Test that headings use proper semantic HTML
  def test_institutes_headings_use_h3_tags
    get root_path
    doc = Nokogiri::HTML(response.body)

    institutes_section = doc.at_css('#institutes')
    institute_articles = institutes_section.css('article')

    institute_articles.each do |article|
      # Verify h3 tag is used (not h2, h4, or other)
      h3 = article.at_css('h3')
      assert h3.present?, "Institute card must use h3 heading tag"

      # Verify no other heading levels are used for the main title
      h2 = article.at_css('h2')
      h4 = article.at_css('h4')
      
      assert h2.nil?, "Institute card should not use h2 for card title (h3 is correct)"
      assert h4.nil?, "Institute card should not use h4 for card title (h3 is correct)"
    end
  end

  # Test that headings have proper styling classes
  def test_institutes_headings_have_proper_styling
    get root_path
    doc = Nokogiri::HTML(response.body)

    institutes_section = doc.at_css('#institutes')
    institute_articles = institutes_section.css('article')

    institute_articles.each do |article|
      h3 = article.at_css('h3')
      next unless h3

      # Verify heading has appropriate CSS classes for styling
      classes = h3['class']
      assert classes.present?, "H3 heading should have CSS classes for styling"

      # Verify serif font is used (per design system)
      assert classes.include?('font-serif'), "H3 heading should use serif font for institutional authority"
    end
  end

  # Test heading hierarchy in institutes section
  def test_institutes_section_heading_hierarchy
    get root_path
    doc = Nokogiri::HTML(response.body)

    institutes_section = doc.at_css('#institutes')
    
    # Verify section has h2 title
    section_h2 = institutes_section.at_css('h2')
    assert section_h2.present?, "Institutes section should have h2 title"
    
    # Verify cards use h3 (proper hierarchy: h2 -> h3)
    institute_articles = institutes_section.css('article')
    institute_articles.each do |article|
      h3 = article.at_css('h3')
      assert h3.present?, "Institute cards should use h3 (one level below section h2)"
    end
  end

  private

  def generate_random_institute
    {
      name: random_string(10, 50),
      short_name: random_string(5, 30),
      location: "#{random_string(5, 20)}, #{random_string(5, 20)}",
      card_heading: "#{random_string(5, 30)} – Planificación con Aurora16"
    }
  end

  def random_string(min_length, max_length)
    length = rand(min_length..max_length)
    (0...length).map { ('a'..'z').to_a[rand(26)] }.join.capitalize
  end
end
