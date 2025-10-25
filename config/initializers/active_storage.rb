# frozen_string_literal: true

# Active Storage configuration for Aurora16

# Configure image processing variants for organization logos
Rails.application.config.after_initialize do
  # Define logo variants for organizations
  # These variants will be generated on-demand when requested

  # Thumbnail variant - for list views and cards (200x200)
  ActiveStorage::Attachment.class_eval do
    def thumbnail
      return unless image?
      variant(resize_to_fill: [ 200, 200 ])
    end
  end

  # Medium variant - for detail views (400x400)
  ActiveStorage::Attachment.class_eval do
    def medium
      return unless image?
      variant(resize_to_fill: [ 400, 400 ])
    end
  end

  # Large variant - for hero sections and large displays (800x800)
  ActiveStorage::Attachment.class_eval do
    def large
      return unless image?
      variant(resize_to_fill: [ 800, 800 ])
    end
  end
end

# Configure Active Storage to use libvips for image processing (faster than ImageMagick)
Rails.application.config.active_storage.variant_processor = :vips
