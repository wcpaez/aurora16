#!/bin/bash
# Script to optimize institute logo images
# Requirements: ImageMagick (for PNG) and cwebp (for WebP conversion)

# Check if required tools are installed
if ! command -v convert &> /dev/null; then
    echo "Error: ImageMagick is not installed. Install with: sudo apt-get install imagemagick"
    exit 1
fi

if ! command -v cwebp &> /dev/null; then
    echo "Error: cwebp is not installed. Install with: sudo apt-get install webp"
    exit 1
fi

# Directory containing source images
SOURCE_DIR="."
OUTPUT_DIR="."

echo "Optimizing institute logos..."

# Process each source image
for img in "$SOURCE_DIR"/*.{jpg,jpeg,png,JPG,JPEG,PNG} 2>/dev/null; do
    if [ -f "$img" ]; then
        # Get filename without extension
        filename=$(basename "$img")
        name="${filename%.*}"
        
        echo "Processing: $filename"
        
        # Resize to maximum 200x200 pixels (maintain aspect ratio)
        # Create PNG version
        convert "$img" -resize 200x200\> -quality 95 "$OUTPUT_DIR/${name}.png"
        echo "  Created: ${name}.png"
        
        # Create WebP version with quality 85
        cwebp -q 85 "$OUTPUT_DIR/${name}.png" -o "$OUTPUT_DIR/${name}.webp"
        echo "  Created: ${name}.webp"
        
        # Display file sizes
        png_size=$(du -h "$OUTPUT_DIR/${name}.png" | cut -f1)
        webp_size=$(du -h "$OUTPUT_DIR/${name}.webp" | cut -f1)
        echo "  PNG size: $png_size, WebP size: $webp_size"
    fi
done

echo "Optimization complete!"
echo ""
echo "Next steps:"
echo "1. Verify image quality and dimensions"
echo "2. Update landing page view if needed"
echo "3. Test images in browser with WebP support and fallback"
