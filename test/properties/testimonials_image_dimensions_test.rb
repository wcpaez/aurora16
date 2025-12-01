# frozen_string_literal: true

require "test_helper"
require "mini_magick"

# Feature: landing-page-seo-optimization, Property 9: Image dimension optimization
class TestimonialsImageDimensionsTest < ActionDispatch::IntegrationTest
  # Property 9: Image dimension optimization
  # For any testimonial avatar image served, the image dimensions should not exceed 128×128 pixels
  # Validates: Requirements 2.5, 5.2
  def test_testimonials_avatar_dimensions_do_not_exceed_128x128
    100.times do
      # Get all avatar image files in the testimonials directory
      avatar_files = Dir.glob(Rails.root.join('app', 'assets', 'images', 'testimonials', 'avatar-*.{png,webp}'))
      
      assert avatar_files.any?, "At least one avatar image file must exist in testimonials directory"

      # Check each avatar image file
      avatar_files.each do |avatar_path|
        # Open the image with MiniMagick
        image = MiniMagick::Image.open(avatar_path)
        
        # Verify width does not exceed 128 pixels
        assert image.width <= 128, 
               "Avatar width must not exceed 128px, but #{File.basename(avatar_path)} has width #{image.width}px"
        
        # Verify height does not exceed 128 pixels
        assert image.height <= 128,
               "Avatar height must not exceed 128px, but #{File.basename(avatar_path)} has height #{image.height}px"
        
        # Verify the image is exactly 128x128 (per spec requirement)
        assert_equal 128, image.width,
                     "Avatar width should be exactly 128px, but #{File.basename(avatar_path)} has width #{image.width}px"
        assert_equal 128, image.height,
                     "Avatar height should be exactly 128px, but #{File.basename(avatar_path)} has height #{image.height}px"
      end
    end
  end

  # Test that WebP versions exist for all PNG avatars
  def test_testimonials_avatars_have_webp_versions
    png_files = Dir.glob(Rails.root.join('app', 'assets', 'images', 'testimonials', 'avatar-*.png'))
    
    png_files.each do |png_path|
      # Get the corresponding WebP path
      webp_path = png_path.sub('.png', '.webp')
      
      assert File.exist?(webp_path),
             "WebP version must exist for #{File.basename(png_path)}"
      
      # Verify WebP file is smaller than PNG (optimization check)
      png_size = File.size(png_path)
      webp_size = File.size(webp_path)
      
      assert webp_size < png_size,
             "WebP version should be smaller than PNG for #{File.basename(png_path)}"
    end
  end

  # Test that avatar images are optimized (reasonable file size)
  def test_testimonials_avatars_are_optimized
    avatar_files = Dir.glob(Rails.root.join('app', 'assets', 'images', 'testimonials', 'avatar-*.webp'))
    
    avatar_files.each do |avatar_path|
      file_size = File.size(avatar_path)
      
      # WebP images at 128x128 with quality 80 should be under 10KB
      max_size = 10 * 1024 # 10KB
      
      assert file_size < max_size,
             "Avatar #{File.basename(avatar_path)} should be under 10KB, but is #{file_size} bytes"
    end
  end

  # Test that all expected avatar files exist
  def test_all_expected_avatar_files_exist
    # We expect 3 avatars (avatar-1, avatar-2, avatar-3)
    expected_avatars = [1, 2, 3]
    
    expected_avatars.each do |num|
      png_path = Rails.root.join('app', 'assets', 'images', 'testimonials', "avatar-#{num}.png")
      webp_path = Rails.root.join('app', 'assets', 'images', 'testimonials', "avatar-#{num}.webp")
      
      assert File.exist?(png_path), "PNG avatar-#{num}.png must exist"
      assert File.exist?(webp_path), "WebP avatar-#{num}.webp must exist"
    end
  end

  # Test that avatar images have correct format
  def test_testimonials_avatars_have_correct_format
    png_files = Dir.glob(Rails.root.join('app', 'assets', 'images', 'testimonials', 'avatar-*.png'))
    webp_files = Dir.glob(Rails.root.join('app', 'assets', 'images', 'testimonials', 'avatar-*.webp'))
    
    # Verify PNG files are actually PNG format
    png_files.each do |png_path|
      image = MiniMagick::Image.open(png_path)
      assert_equal 'PNG', image.type, "#{File.basename(png_path)} must be PNG format"
    end
    
    # Verify WebP files are actually WebP format
    webp_files.each do |webp_path|
      image = MiniMagick::Image.open(webp_path)
      assert_equal 'WEBP', image.type, "#{File.basename(webp_path)} must be WebP format"
    end
  end

  # Test that images maintain aspect ratio (square)
  def test_testimonials_avatars_maintain_square_aspect_ratio
    avatar_files = Dir.glob(Rails.root.join('app', 'assets', 'images', 'testimonials', 'avatar-*.{png,webp}'))
    
    avatar_files.each do |avatar_path|
      image = MiniMagick::Image.open(avatar_path)
      
      # Verify aspect ratio is 1:1 (square)
      assert_equal image.width, image.height,
                   "Avatar #{File.basename(avatar_path)} must be square (width == height)"
    end
  end
end
