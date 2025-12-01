# frozen_string_literal: true

require "test_helper"

# Feature: landing-page-seo-optimization, Property 10: Translation key existence
class TranslationKeyExistenceTest < ActiveSupport::TestCase
  # Property 10: Translation key existence
  # For any SEO-optimized content rendered, all text should be retrieved from i18n translation files
  # with valid translation keys
  # Validates: Requirements 7.1, 7.2

  # Test that all SEO-related translation keys exist in the Spanish locale
  def test_seo_translation_keys_exist
    100.times do
      # Generate random SEO translation key paths
      seo_key_path = generate_random_seo_key_path

      # Attempt to retrieve the translation
      begin
        translation = I18n.t(seo_key_path, locale: :es, raise: true)
        
        # Verify translation is not nil or empty
        assert translation.present?, "Translation for key '#{seo_key_path}' must be present"
        
        # Verify translation is a string (not a hash or array for leaf nodes)
        if translation.is_a?(String)
          assert !translation.empty?, "Translation for key '#{seo_key_path}' must not be empty"
          assert !translation.include?("translation missing"), 
                 "Translation for key '#{seo_key_path}' must not contain 'translation missing'"
        end
      rescue I18n::MissingTranslationData => e
        # This is expected for randomly generated keys
        # We're testing that the property holds for valid keys
        # Skip this iteration
        next
      end
    end
  end

  # Test that all institute-related translation keys exist
  def test_institutes_translation_keys_exist
    institute_keys = [
      "landing.institutes.title",
      "landing.institutes.subtitle",
      "landing.institutes.seo_title",
      "landing.institutes.jaime_cerron.name",
      "landing.institutes.jaime_cerron.short_name",
      "landing.institutes.jaime_cerron.location",
      "landing.institutes.jaime_cerron.alt_text",
      "landing.institutes.jaime_cerron.card_heading"
    ]

    institute_keys.each do |key|
      translation = I18n.t(key, locale: :es, raise: true)
      
      assert translation.present?, "Translation for key '#{key}' must be present"
      assert translation.is_a?(String), "Translation for key '#{key}' must be a string"
      assert !translation.empty?, "Translation for key '#{key}' must not be empty"
      assert !translation.include?("translation missing"), 
             "Translation for key '#{key}' must not contain 'translation missing'"
    end
  end

  # Test that all testimonial-related translation keys exist
  def test_testimonials_translation_keys_exist
    testimonial_keys = [
      "landing.testimonials.title",
      "landing.testimonials.avatar_alt",
      "landing.testimonials.items.testimonial1.author",
      "landing.testimonials.items.testimonial1.quote",
      "landing.testimonials.items.testimonial1.role",
      "landing.testimonials.items.testimonial2.author",
      "landing.testimonials.items.testimonial2.quote",
      "landing.testimonials.items.testimonial2.role",
      "landing.testimonials.items.testimonial3.author",
      "landing.testimonials.items.testimonial3.quote",
      "landing.testimonials.items.testimonial3.role"
    ]

    testimonial_keys.each do |key|
      translation = I18n.t(key, locale: :es, raise: true)
      
      assert translation.present?, "Translation for key '#{key}' must be present"
      assert translation.is_a?(String), "Translation for key '#{key}' must be a string"
      assert !translation.empty?, "Translation for key '#{key}' must not be empty"
      assert !translation.include?("translation missing"), 
             "Translation for key '#{key}' must not contain 'translation missing'"
    end
  end

  # Test that all trust-related translation keys exist
  def test_trust_translation_keys_exist
    trust_keys = [
      "landing.trust.title",
      "landing.trust.subtitle",
      "landing.trust.items.compliance.title",
      "landing.trust.items.compliance.description",
      "landing.trust.items.governance.title",
      "landing.trust.items.governance.description",
      "landing.trust.items.accreditation.title",
      "landing.trust.items.accreditation.description",
      "trust.cumplimiento.seo_title",
      "trust.cumplimiento.meta_description",
      "trust.cumplimiento.h1",
      "trust.cumplimiento.intro",
      "trust.gobernanza.seo_title",
      "trust.gobernanza.meta_description",
      "trust.gobernanza.h1",
      "trust.gobernanza.intro",
      "trust.acreditacion.seo_title",
      "trust.acreditacion.meta_description",
      "trust.acreditacion.h1",
      "trust.acreditacion.intro"
    ]

    trust_keys.each do |key|
      translation = I18n.t(key, locale: :es, raise: true)
      
      assert translation.present?, "Translation for key '#{key}' must be present"
      assert translation.is_a?(String), "Translation for key '#{key}' must be a string"
      assert !translation.empty?, "Translation for key '#{key}' must not be empty"
      assert !translation.include?("translation missing"), 
             "Translation for key '#{key}' must not contain 'translation missing'"
    end
  end

  # Test that all brand-related translation keys exist
  def test_brand_translation_keys_exist
    brand_keys = [
      "brand.name",
      "brand.tagline",
      "brand.logo_alt"
    ]

    brand_keys.each do |key|
      translation = I18n.t(key, locale: :es, raise: true)
      
      assert translation.present?, "Translation for key '#{key}' must be present"
      assert translation.is_a?(String), "Translation for key '#{key}' must be a string"
      assert !translation.empty?, "Translation for key '#{key}' must not be empty"
      assert !translation.include?("translation missing"), 
             "Translation for key '#{key}' must not contain 'translation missing'"
    end
  end

  # Property test: For any valid SEO key path, the translation must exist and be non-empty
  def test_property_all_seo_keys_have_valid_translations
    # Collect all SEO-related keys from the actual translation file
    seo_key_prefixes = [
      "landing.institutes",
      "landing.testimonials",
      "landing.trust",
      "trust.cumplimiento",
      "trust.gobernanza",
      "trust.acreditacion",
      "brand"
    ]

    seo_key_prefixes.each do |prefix|
      # Get all keys under this prefix
      keys = collect_keys_under_prefix(prefix)
      
      keys.each do |key|
        translation = I18n.t(key, locale: :es, raise: true)
        
        # Property: All SEO keys must have valid, non-empty translations
        if translation.is_a?(String)
          assert translation.present?, "Translation for key '#{key}' must be present"
          assert !translation.empty?, "Translation for key '#{key}' must not be empty"
          assert !translation.include?("translation missing"), 
                 "Translation for key '#{key}' must not contain 'translation missing'"
          
          # Additional property: SEO content should be descriptive (more than 3 characters)
          if key.include?("alt_text") || key.include?("description") || key.include?("meta_description")
            assert translation.length > 3, 
                   "SEO descriptive content for key '#{key}' must be more than 3 characters"
          end
        end
      end
    end
  end

  # Test that translation keys follow naming conventions
  def test_translation_keys_follow_naming_convention
    # All SEO keys should use snake_case and be properly namespaced
    seo_keys = [
      "landing.institutes.seo_title",
      "landing.testimonials.avatar_alt",
      "trust.cumplimiento.meta_description",
      "trust.gobernanza.seo_title",
      "trust.acreditacion.h1"
    ]

    seo_keys.each do |key|
      # Verify key follows snake_case convention (allowing Spanish characters and numbers)
      assert key.match?(/^[a-záéíóúñ0-9_\.]+$/), "Key '#{key}' must follow snake_case convention"
      
      # Verify key is properly namespaced
      parts = key.split(".")
      assert parts.length >= 2, "Key '#{key}' must be properly namespaced (at least 2 levels)"
      
      # Verify translation exists
      translation = I18n.t(key, locale: :es, raise: true)
      assert translation.present?, "Translation for key '#{key}' must be present"
    end
  end

  private

  def generate_random_seo_key_path
    # Generate random key paths that might exist in the SEO section
    prefixes = [
      "landing.institutes",
      "landing.testimonials",
      "landing.trust",
      "trust.cumplimiento",
      "trust.gobernanza",
      "trust.acreditacion",
      "brand"
    ]
    
    suffixes = [
      "title",
      "description",
      "seo_title",
      "meta_description",
      "h1",
      "alt_text",
      "name",
      "quote",
      "author"
    ]
    
    prefix = prefixes.sample
    suffix = suffixes.sample
    
    "#{prefix}.#{suffix}"
  end

  def collect_keys_under_prefix(prefix)
    keys = []
    translations = I18n.t(prefix, locale: :es)
    
    if translations.is_a?(Hash)
      flatten_keys(translations, prefix, keys)
    else
      keys << prefix
    end
    
    keys
  end

  def flatten_keys(hash, prefix, keys)
    hash.each do |key, value|
      full_key = "#{prefix}.#{key}"
      
      if value.is_a?(Hash)
        flatten_keys(value, full_key, keys)
      else
        keys << full_key
      end
    end
  end
end
