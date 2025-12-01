# frozen_string_literal: true

require "test_helper"

# Feature: landing-page-seo-optimization, Property 6: Trust card heading tags
class TrustCardHeadingTest < ActionDispatch::IntegrationTest
  # Property 6: Trust card heading tags
  # For any trust card rendered on the landing page, the card should use
  # an h3 heading element with one of the optimized texts:
  # "Cumplimiento normativo", "Gobernanza institucional", or "Acreditación y calidad"
  # Validates: Requirements 3.1
  
  EXPECTED_TRUST_HEADINGS = [
    "Cumplimiento normativo",
    "Gobernanza institucional",
    "Acreditación y calidad"
  ].freeze

  def test_trust_card_heading_tags
    100.times do
      # Visit the landing page
      get root_path

      # Parse the HTML response
      doc = Nokogiri::HTML(response.body)

      # Find the trust section
      trust_section = doc.at_css('#trust')
      assert trust_section.present?, "Trust section must be present on landing page"

      # Find all trust article elements
      trust_articles = trust_section.css('article')
      assert_equal 3, trust_articles.count, "Trust section must have exactly 3 trust cards"

      # Check each trust article
      trust_articles.each do |article|
        # Find the h3 heading element
        h3 = article.at_css('h3')
        assert h3.present?, "Trust article must contain an h3 heading element"

        # Verify heading text is present and not empty
        heading_text = h3.text.strip
        assert heading_text.present?, "H3 heading must have text content"
        assert !heading_text.empty?, "H3 heading text must not be empty"

        # Verify heading matches one of the expected optimized texts
        assert EXPECTED_TRUST_HEADINGS.include?(heading_text),
               "Trust card heading must be one of: #{EXPECTED_TRUST_HEADINGS.join(', ')}. Got: '#{heading_text}'"
      end

      # Verify all three expected headings are present
      found_headings = trust_articles.map { |article| article.at_css('h3')&.text&.strip }.compact
      EXPECTED_TRUST_HEADINGS.each do |expected_heading|
        assert found_headings.include?(expected_heading),
               "Trust section must include heading: '#{expected_heading}'"
      end
    end
  end

  # Test that trust card headings use proper semantic HTML
  def test_trust_cards_use_h3_tags
    get root_path
    doc = Nokogiri::HTML(response.body)

    trust_section = doc.at_css('#trust')
    trust_articles = trust_section.css('article')

    trust_articles.each do |article|
      # Verify h3 tag is used (not h2, h4, or other)
      h3 = article.at_css('h3')
      assert h3.present?, "Trust card must use h3 heading tag"

      # Verify no other heading levels are used for the main title
      h2 = article.at_css('h2')
      h4 = article.at_css('h4')
      
      assert h2.nil?, "Trust card should not use h2 for card title (h3 is correct)"
      assert h4.nil?, "Trust card should not use h4 for card title (h3 is correct)"
    end
  end

  # Test that trust card headings have proper styling classes
  def test_trust_card_headings_have_proper_styling
    get root_path
    doc = Nokogiri::HTML(response.body)

    trust_section = doc.at_css('#trust')
    trust_articles = trust_section.css('article')

    trust_articles.each do |article|
      h3 = article.at_css('h3')
      next unless h3

      # Verify heading has appropriate CSS classes for styling
      classes = h3['class']
      assert classes.present?, "H3 heading should have CSS classes for styling"

      # Verify serif font is used (per design system)
      assert classes.include?('font-serif'), "H3 heading should use serif font for institutional authority"
    end
  end

  # Test heading hierarchy in trust section
  def test_trust_section_heading_hierarchy
    get root_path
    doc = Nokogiri::HTML(response.body)

    trust_section = doc.at_css('#trust')
    
    # Verify section has h2 title
    section_h2 = trust_section.at_css('h2')
    assert section_h2.present?, "Trust section should have h2 title"
    
    # Verify cards use h3 (proper hierarchy: h2 -> h3)
    trust_articles = trust_section.css('article')
    trust_articles.each do |article|
      h3 = article.at_css('h3')
      assert h3.present?, "Trust cards should use h3 (one level below section h2)"
    end
  end

  # Test that trust card headings use i18n translations
  def test_trust_card_headings_use_i18n
    get root_path
    doc = Nokogiri::HTML(response.body)

    trust_section = doc.at_css('#trust')
    trust_articles = trust_section.css('article')

    # Verify headings match i18n translations
    expected_compliance = I18n.t('landing.trust.items.compliance.title')
    expected_governance = I18n.t('landing.trust.items.governance.title')
    expected_accreditation = I18n.t('landing.trust.items.accreditation.title')

    found_headings = trust_articles.map { |article| article.at_css('h3')&.text&.strip }.compact

    assert found_headings.include?(expected_compliance),
           "Trust section must include compliance heading from i18n: '#{expected_compliance}'"
    assert found_headings.include?(expected_governance),
           "Trust section must include governance heading from i18n: '#{expected_governance}'"
    assert found_headings.include?(expected_accreditation),
           "Trust section must include accreditation heading from i18n: '#{expected_accreditation}'"
  end

  # Test that trust cards have "Leer más" links with clean URLs
  def test_trust_cards_have_read_more_links
    get root_path
    doc = Nokogiri::HTML(response.body)

    trust_section = doc.at_css('#trust')
    trust_articles = trust_section.css('article')

    expected_urls = [
      '/confianza/cumplimiento',
      '/confianza/gobernanza',
      '/confianza/acreditacion'
    ]

    trust_articles.each do |article|
      # Find the "Leer más" link
      link = article.at_css('a')
      assert link.present?, "Trust card must have a 'Leer más' link"

      # Verify link text
      link_text = link.text.strip
      assert link_text.include?('Leer más'), "Link should contain 'Leer más' text"

      # Verify link has clean URL
      href = link['href']
      assert expected_urls.include?(href),
             "Trust card link must use clean URL. Expected one of: #{expected_urls.join(', ')}. Got: '#{href}'"

      # Verify link has rel="follow" attribute
      rel = link['rel']
      assert_equal 'follow', rel, "Trust card link must have rel='follow' attribute for SEO"
    end
  end

  # Test that all three trust cards are present
  def test_all_three_trust_cards_present
    get root_path
    doc = Nokogiri::HTML(response.body)

    trust_section = doc.at_css('#trust')
    trust_articles = trust_section.css('article')

    assert_equal 3, trust_articles.count, "Trust section must have exactly 3 trust cards"

    # Verify each card has the required elements
    trust_articles.each do |article|
      # Icon container
      icon_container = article.at_css('.inline-flex')
      assert icon_container.present?, "Trust card must have icon container"

      # SVG icon
      svg = article.at_css('svg')
      assert svg.present?, "Trust card must have SVG icon"

      # H3 heading
      h3 = article.at_css('h3')
      assert h3.present?, "Trust card must have h3 heading"

      # Description paragraph
      description = article.at_css('p')
      assert description.present?, "Trust card must have description paragraph"

      # "Leer más" link
      link = article.at_css('a')
      assert link.present?, "Trust card must have 'Leer más' link"
    end
  end
end
