# frozen_string_literal: true

require "test_helper"

# Feature: landing-page-seo-optimization, Property 4: Avatar alt text
class TestimonialsAvatarAltTextTest < ActionDispatch::IntegrationTest
  # Property 4: Avatar alt text
  # For any testimonial avatar rendered on the landing page, the image element should include
  # an alt attribute with the text "Foto del docente que brinda el testimonio"
  # Validates: Requirements 2.4
  def test_testimonials_avatar_alt_text_completeness
    100.times do
      # Visit the landing page
      get root_path

      # Parse the HTML response
      doc = Nokogiri::HTML(response.body)

      # Find the testimonials section
      testimonials_section = doc.at_css('#testimonials')
      assert testimonials_section.present?, "Testimonials section must be present on landing page"

      # Find all testimonial article elements
      testimonial_articles = testimonials_section.css('article')
      assert testimonial_articles.any?, "At least one testimonial article must be present"

      # Check each testimonial article
      testimonial_articles.each do |article|
        # Find the image element (avatar)
        img = article.at_css('img')
        assert img.present?, "Testimonial article must contain an img element (avatar)"

        # Verify alt attribute is present
        alt_text = img['alt']
        assert alt_text.present?, "Avatar image must have an alt attribute"
        assert !alt_text.empty?, "Alt attribute must not be empty"

        # Verify alt text matches the expected translation
        expected_alt = I18n.t('landing.testimonials.avatar_alt')
        assert_equal expected_alt, alt_text,
                     "Avatar alt text must match the i18n translation: '#{expected_alt}'"
      end
    end
  end

  # Test that avatar images have proper dimensions (128x128)
  def test_testimonials_avatars_have_correct_dimensions
    get root_path
    doc = Nokogiri::HTML(response.body)

    testimonials_section = doc.at_css('#testimonials')
    testimonial_articles = testimonials_section.css('article')

    testimonial_articles.each do |article|
      img = article.at_css('img')
      next unless img

      # Verify width and height attributes are present
      width = img['width']
      height = img['height']

      assert width.present?, "Avatar image must have width attribute"
      assert height.present?, "Avatar image must have height attribute"

      # Verify dimensions are exactly 128x128 per spec
      assert_equal "128", width, "Avatar width should be 128 pixels"
      assert_equal "128", height, "Avatar height should be 128 pixels"
    end
  end

  # Test that avatar images use lazy loading
  def test_testimonials_avatars_use_lazy_loading
    get root_path
    doc = Nokogiri::HTML(response.body)

    testimonials_section = doc.at_css('#testimonials')
    testimonial_articles = testimonials_section.css('article')

    testimonial_articles.each do |article|
      img = article.at_css('img')
      next unless img

      # Verify loading attribute is set to lazy
      loading = img['loading']
      assert_equal "lazy", loading, "Avatar image should use lazy loading"
    end
  end

  # Test that avatar images have rounded-full class for circular display
  def test_testimonials_avatars_have_circular_styling
    get root_path
    doc = Nokogiri::HTML(response.body)

    testimonials_section = doc.at_css('#testimonials')
    testimonial_articles = testimonials_section.css('article')

    testimonial_articles.each do |article|
      img = article.at_css('img')
      next unless img

      # Verify the image has rounded-full class for circular display
      classes = img['class']
      assert classes.present?, "Avatar image must have CSS classes"
      assert classes.include?("rounded-full"), "Avatar image should have 'rounded-full' class for circular display"
    end
  end

  # Test that all testimonials have avatars
  def test_all_testimonials_have_avatars
    get root_path
    doc = Nokogiri::HTML(response.body)

    testimonials_section = doc.at_css('#testimonials')
    testimonial_articles = testimonials_section.css('article')

    # Verify we have the expected number of testimonials (3)
    assert_equal 3, testimonial_articles.count, "Should have exactly 3 testimonials"

    # Verify each testimonial has an avatar
    testimonial_articles.each_with_index do |article, index|
      img = article.at_css('img')
      assert img.present?, "Testimonial #{index + 1} must have an avatar image"
    end
  end
end
