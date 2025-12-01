# frozen_string_literal: true

require "test_helper"

# Feature: landing-page-seo-optimization, Property 3: Review microdata completeness
class ReviewMicrodataTest < ActiveSupport::TestCase
  include SeoHelper

  # Property 3: Review microdata completeness
  # For any testimonial rendered on the landing page, the testimonial element should include
  # Schema.org Review microdata with all required fields: author, reviewBody, and itemReviewed
  # Validates: Requirements 2.1, 2.2, 2.3
  def test_review_microdata_completeness
    100.times do
      # Generate random test data
      author = random_string(5, 100)
      review_body = random_string(10, 500)
      item_reviewed = random_string(5, 100)
      image = [ nil, random_string(10, 200) ].sample

      result = review_microdata(
        author: author,
        review_body: review_body,
        item_reviewed: item_reviewed,
        image: image
      )

      # Verify the result is a hash
      assert result.is_a?(Hash), "Result must be a hash"

      # Verify required Schema.org fields
      assert_equal "https://schema.org", result[:"@context"], "Must have Schema.org context"
      assert_equal "Review", result[:"@type"], "Must be of type Review"

      # Verify author field with Person type
      assert result[:author].present?, "Author field must be present"
      assert_equal "Person", result[:author][:"@type"], "Author must be of type Person"
      assert_equal author, result[:author][:name], "Author name must match input"

      # Verify reviewBody field
      assert_equal review_body, result[:reviewBody], "Review body must match input"

      # Verify itemReviewed field with Product type
      assert result[:itemReviewed].present?, "ItemReviewed field must be present"
      assert_equal "Product", result[:itemReviewed][:"@type"], "ItemReviewed must be of type Product"
      assert_equal item_reviewed, result[:itemReviewed][:name], "ItemReviewed name must match input"

      # Verify image field handling (optional)
      if image.nil?
        assert_nil result[:image], "Image should be nil when not provided"
      else
        assert_equal image, result[:image], "Image must match input when provided"
      end

      # Verify compact removes nil values
      assert result.values.none?(&:nil?), "Result should not contain nil values"
    end
  end

  private

  def random_string(min_length, max_length)
    length = rand(min_length..max_length)
    (0...length).map { (65 + rand(26)).chr }.join
  end
end
