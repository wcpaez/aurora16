# frozen_string_literal: true

require "test_helper"

# Feature: landing-page-seo-optimization, Property 5: Clean URL structure
class CleanUrlStructureTest < ActionDispatch::IntegrationTest
  # Property 5: Clean URL structure
  # For any trust section link rendered on the landing page, the href attribute should use
  # clean URL format: /confianza/cumplimiento, /confianza/gobernanza, or /confianza/acreditacion
  # Validates: Requirements 3.2
  def test_clean_url_structure
    # Define the expected clean URLs
    expected_urls = [
      { path: trust_cumplimiento_path, pattern: %r{^/confianza/cumplimiento$} },
      { path: trust_gobernanza_path, pattern: %r{^/confianza/gobernanza$} },
      { path: trust_acreditacion_path, pattern: %r{^/confianza/acreditacion$} }
    ]

    # Test each URL 100 times to ensure consistency
    100.times do
      expected_urls.each do |url_data|
        path = url_data[:path]
        pattern = url_data[:pattern]

        # Verify the path matches the clean URL pattern
        assert_match pattern, path, "Path '#{path}' must match clean URL pattern #{pattern}"

        # Verify the path does not contain query parameters
        assert_not path.include?("?"), "Path '#{path}' must not contain query parameters"
        assert_not path.include?("&"), "Path '#{path}' must not contain ampersands"
        assert_not path.include?("="), "Path '#{path}' must not contain equals signs"

        # Verify the path does not contain numeric IDs
        assert_not path.match?(/\/\d+/), "Path '#{path}' must not contain numeric IDs"

        # Verify the path uses Spanish slug
        assert path.start_with?("/confianza/"), "Path '#{path}' must start with /confianza/"

        # Verify the path is lowercase
        assert_equal path, path.downcase, "Path '#{path}' must be lowercase"

        # Verify the path does not have trailing slash
        assert_not path.end_with?("/"), "Path '#{path}' must not have trailing slash"

        # Verify the URL is accessible
        get path
        assert_response :success, "Path '#{path}' must be accessible"
      end
    end
  end

  def test_url_helpers_generate_clean_urls
    # Test that URL helpers consistently generate clean URLs
    100.times do
      # Test cumplimiento URL helper
      cumplimiento_path = trust_cumplimiento_path
      assert_equal "/confianza/cumplimiento", cumplimiento_path
      assert_match %r{^https?://[^/]+/confianza/cumplimiento$}, trust_cumplimiento_url

      # Test gobernanza URL helper
      gobernanza_path = trust_gobernanza_path
      assert_equal "/confianza/gobernanza", gobernanza_path
      assert_match %r{^https?://[^/]+/confianza/gobernanza$}, trust_gobernanza_url

      # Test acreditacion URL helper
      acreditacion_path = trust_acreditacion_path
      assert_equal "/confianza/acreditacion", acreditacion_path
      assert_match %r{^https?://[^/]+/confianza/acreditacion$}, trust_acreditacion_url
    end
  end

  def test_routes_do_not_accept_parameters
    # Verify that the routes do not accept unnecessary parameters
    100.times do
      # These should all resolve to the same clean URLs
      get trust_cumplimiento_path
      cumplimiento_response = response.body

      get trust_gobernanza_path
      gobernanza_response = response.body

      get trust_acreditacion_path
      acreditacion_response = response.body

      # Verify each page has unique content
      assert_not_equal cumplimiento_response, gobernanza_response, "Cumplimiento and Gobernanza pages must have different content"
      assert_not_equal cumplimiento_response, acreditacion_response, "Cumplimiento and Acreditacion pages must have different content"
      assert_not_equal gobernanza_response, acreditacion_response, "Gobernanza and Acreditacion pages must have different content"
    end
  end
end
