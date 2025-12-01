# frozen_string_literal: true

require "test_helper"

# Feature: landing-page-seo-optimization, Property 8: Article structured data completeness
class ArticleMicrodataTest < ActiveSupport::TestCase
  include SeoHelper

  # Property 8: Article structured data completeness
  # For any trust detail page rendered, the page should include Schema.org Article structured data
  # with all required fields: headline, description, author, publisher (with name and logo)
  # Validates: Requirements 3.5
  def test_article_microdata_completeness
    100.times do
      # Generate random test data
      headline = random_string(10, 200)
      description = random_string(20, 500)
      author = random_string(5, 100)
      publisher_name = random_string(5, 100)
      publisher_logo = random_string(10, 200)
      date_published = [ nil, Time.current.iso8601 ].sample
      date_modified = [ nil, Time.current.iso8601 ].sample

      result = article_microdata(
        headline: headline,
        description: description,
        author: author,
        publisher_name: publisher_name,
        publisher_logo: publisher_logo,
        date_published: date_published,
        date_modified: date_modified
      )

      # Verify the result is a hash
      assert result.is_a?(Hash), "Result must be a hash"

      # Verify required Schema.org fields
      assert_equal "https://schema.org", result[:"@context"], "Must have Schema.org context"
      assert_equal "Article", result[:"@type"], "Must be of type Article"

      # Verify headline and description
      assert_equal headline, result[:headline], "Headline must match input"
      assert_equal description, result[:description], "Description must match input"

      # Verify author field with Organization type
      assert result[:author].present?, "Author field must be present"
      assert_equal "Organization", result[:author][:"@type"], "Author must be of type Organization"
      assert_equal author, result[:author][:name], "Author name must match input"

      # Verify publisher field with Organization type and logo
      assert result[:publisher].present?, "Publisher field must be present"
      assert_equal "Organization", result[:publisher][:"@type"], "Publisher must be of type Organization"
      assert_equal publisher_name, result[:publisher][:name], "Publisher name must match input"

      # Verify publisher logo with ImageObject type
      assert result[:publisher][:logo].present?, "Publisher logo must be present"
      assert_equal "ImageObject", result[:publisher][:logo][:"@type"], "Logo must be of type ImageObject"
      assert_equal publisher_logo, result[:publisher][:logo][:url], "Logo URL must match input"

      # Verify date fields (should use provided dates or current timestamp)
      assert result[:datePublished].present?, "DatePublished must be present"
      assert result[:dateModified].present?, "DateModified must be present"

      if date_published
        assert_equal date_published, result[:datePublished], "DatePublished must match input when provided"
      else
        # Should be a valid ISO8601 timestamp
        assert_match(/\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}/, result[:datePublished], "DatePublished must be valid ISO8601")
      end

      if date_modified
        assert_equal date_modified, result[:dateModified], "DateModified must match input when provided"
      else
        # Should be a valid ISO8601 timestamp
        assert_match(/\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}/, result[:dateModified], "DateModified must be valid ISO8601")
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
