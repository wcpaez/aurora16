# frozen_string_literal: true

require "test_helper"

# Feature: landing-page-seo-optimization, Property 7: Unique h1 per page
class UniqueH1PerPageTest < ActionDispatch::IntegrationTest
  # Property 7: Unique h1 per page
  # For any page rendered by the application, the page should contain exactly one h1 heading element
  # Validates: Requirements 4.1
  def test_unique_h1_on_landing_page
    # Test landing page 100 times
    100.times do
      get root_path
      assert_response :success

      doc = Nokogiri::HTML(response.body)
      h1_elements = doc.css('h1')

      assert_equal 1, h1_elements.count, "Landing page must have exactly one h1 heading, found #{h1_elements.count}"
    end
  end

  def test_unique_h1_on_cumplimiento_page
    # Test cumplimiento page 100 times
    100.times do
      get trust_cumplimiento_path
      assert_response :success

      doc = Nokogiri::HTML(response.body)
      h1_elements = doc.css('h1')

      assert_equal 1, h1_elements.count, "Cumplimiento page must have exactly one h1 heading, found #{h1_elements.count}"

      # Verify h1 content is unique and matches expected text
      h1_text = h1_elements.first.text.strip
      expected_text = I18n.t('trust.cumplimiento.h1')
      assert_equal expected_text, h1_text, "H1 text must match translation key"
    end
  end

  def test_unique_h1_on_gobernanza_page
    # Test gobernanza page 100 times
    100.times do
      get trust_gobernanza_path
      assert_response :success

      doc = Nokogiri::HTML(response.body)
      h1_elements = doc.css('h1')

      assert_equal 1, h1_elements.count, "Gobernanza page must have exactly one h1 heading, found #{h1_elements.count}"

      # Verify h1 content is unique and matches expected text
      h1_text = h1_elements.first.text.strip
      expected_text = I18n.t('trust.gobernanza.h1')
      assert_equal expected_text, h1_text, "H1 text must match translation key"
    end
  end

  def test_unique_h1_on_acreditacion_page
    # Test acreditacion page 100 times
    100.times do
      get trust_acreditacion_path
      assert_response :success

      doc = Nokogiri::HTML(response.body)
      h1_elements = doc.css('h1')

      assert_equal 1, h1_elements.count, "Acreditacion page must have exactly one h1 heading, found #{h1_elements.count}"

      # Verify h1 content is unique and matches expected text
      h1_text = h1_elements.first.text.strip
      expected_text = I18n.t('trust.acreditacion.h1')
      assert_equal expected_text, h1_text, "H1 text must match translation key"
    end
  end

  def test_h1_uniqueness_across_trust_pages
    # Verify that each trust page has a different h1 text
    100.times do
      # Get all three pages
      get trust_cumplimiento_path
      cumplimiento_h1 = Nokogiri::HTML(response.body).css('h1').first.text.strip

      get trust_gobernanza_path
      gobernanza_h1 = Nokogiri::HTML(response.body).css('h1').first.text.strip

      get trust_acreditacion_path
      acreditacion_h1 = Nokogiri::HTML(response.body).css('h1').first.text.strip

      # Verify all h1 texts are different
      assert_not_equal cumplimiento_h1, gobernanza_h1, "Cumplimiento and Gobernanza pages must have different h1 text"
      assert_not_equal cumplimiento_h1, acreditacion_h1, "Cumplimiento and Acreditacion pages must have different h1 text"
      assert_not_equal gobernanza_h1, acreditacion_h1, "Gobernanza and Acreditacion pages must have different h1 text"
    end
  end

  def test_h1_is_first_heading_in_hierarchy
    # Verify that h1 appears before any h2 or h3 elements
    pages = [
      { path: trust_cumplimiento_path, name: "Cumplimiento" },
      { path: trust_gobernanza_path, name: "Gobernanza" },
      { path: trust_acreditacion_path, name: "Acreditacion" }
    ]

    100.times do
      pages.each do |page_data|
        get page_data[:path]
        assert_response :success

        doc = Nokogiri::HTML(response.body)

        # Get all heading elements
        all_headings = doc.css('h1, h2, h3, h4, h5, h6')

        # Find the first heading
        first_heading = all_headings.first

        assert_not_nil first_heading, "#{page_data[:name]} page must have at least one heading"
        assert_equal 'h1', first_heading.name.downcase, "First heading on #{page_data[:name]} page must be h1, found #{first_heading.name}"
      end
    end
  end
end
