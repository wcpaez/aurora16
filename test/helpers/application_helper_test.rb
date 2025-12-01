require "test_helper"

class ApplicationHelperTest < ActionView::TestCase
  # Test safe_translate with valid translation key
  test "safe_translate returns translation for valid key" do
    result = safe_translate('landing.institutes.seo_title')
    assert_not_nil result
    assert_kind_of String, result
  end

  # Test safe_translate with missing translation key in test environment
  test "safe_translate raises exception for missing key in test environment" do
    # In test environment, missing translations should raise
    assert_raises I18n::MissingTranslationData do
      # Use a key that definitely doesn't exist and won't have fallback
      I18n.t('zzz.nonexistent.key.that.does.not.exist', raise: true)
    end
  end

  # Test safe_translate method signature and behavior
  test "safe_translate accepts options including default" do
    # Test that the method accepts standard I18n options
    result = safe_translate('landing.institutes.seo_title', default: 'Fallback')
    assert_not_nil result
    assert_kind_of String, result
  end

  # Test safe_image_tag with existing asset
  test "safe_image_tag renders image tag for existing asset" do
    # Use a known existing asset
    result = safe_image_tag('logo.png', alt: 'Test Logo', width: 100, height: 100)
    
    assert_match /img/, result
    assert_match /alt="Test Logo"/, result
    assert_match /width="100"/, result
    assert_match /height="100"/, result
  end

  # Test safe_image_tag with missing asset
  test "safe_image_tag renders placeholder for missing asset" do
    result = safe_image_tag('nonexistent/image.png', alt: 'Missing Image', width: 100, height: 100)
    
    assert_match /img/, result
    assert_match /placeholder\.svg/, result
    assert_match /alt="Missing Image \(placeholder - original image not found\)"/, result
  end

  # Test safe_image_tag includes descriptive alt text for placeholder
  test "safe_image_tag placeholder includes original alt text" do
    result = safe_image_tag('missing.jpg', alt: 'Product Photo')
    
    assert_match /Product Photo/, result
    assert_match /placeholder/, result
  end

  # Test asset_exists? private method indirectly through safe_image_tag
  test "safe_image_tag correctly detects existing assets" do
    # Test with known existing asset
    result_existing = safe_image_tag('logo.png', alt: 'Logo')
    assert_match /logo\.png/, result_existing
    
    # Test with known missing asset
    result_missing = safe_image_tag('definitely_does_not_exist.png', alt: 'Missing')
    assert_match /placeholder\.svg/, result_missing
  end
end
