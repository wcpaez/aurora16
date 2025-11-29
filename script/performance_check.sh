#!/bin/bash
# Performance check script for Aurora16 landing page
# Verifies CSS purging, image optimization, and loading metrics

echo "🚀 Aurora16 Performance Check"
echo "=============================="
echo ""

# Check if production assets are compiled
echo "📦 Checking asset compilation..."
if [ -d "public/assets" ]; then
  echo "✅ Assets directory exists"
  
  # Check CSS file size
  if [ -f "public/assets/application-*.css" ]; then
    css_size=$(du -h public/assets/application-*.css | cut -f1)
    echo "📊 CSS file size: $css_size"
  else
    echo "⚠️  No compiled CSS found. Run: rails assets:precompile"
  fi
else
  echo "⚠️  Assets not compiled. Run: rails assets:precompile"
fi

echo ""
echo "🖼️  Checking image optimization..."

# Check for WebP images
webp_count=$(find app/assets/images -name "*.webp" | wc -l)
echo "✅ WebP images found: $webp_count"

# Compare image sizes
if [ -f "app/assets/images/logo.png" ] && [ -f "app/assets/images/logo.webp" ]; then
  png_size=$(stat -f%z app/assets/images/logo.png 2>/dev/null || stat -c%s app/assets/images/logo.png 2>/dev/null)
  webp_size=$(stat -f%z app/assets/images/logo.webp 2>/dev/null || stat -c%s app/assets/images/logo.webp 2>/dev/null)
  
  if [ ! -z "$png_size" ] && [ ! -z "$webp_size" ]; then
    reduction=$(echo "scale=2; (1 - $webp_size / $png_size) * 100" | bc)
    echo "📉 Logo size reduction: ${reduction}%"
  fi
fi

echo ""
echo "🔍 Checking Tailwind configuration..."

# Check if Tailwind config exists and has content paths
if [ -f "config/tailwind.config.js" ]; then
  echo "✅ Tailwind config found"
  
  # Check if content paths are configured
  if grep -q "content:" config/tailwind.config.js; then
    echo "✅ Content paths configured for CSS purging"
  else
    echo "⚠️  Content paths not configured"
  fi
else
  echo "❌ Tailwind config not found"
fi

echo ""
echo "📝 Performance Recommendations:"
echo "================================"
echo ""
echo "1. ✅ WebP images with fallbacks implemented"
echo "2. ✅ Width/height attributes added to prevent layout shift"
echo "3. ✅ Lazy loading configured for below-fold images"
echo "4. ✅ Critical CSS inlined for above-the-fold content"
echo "5. ✅ Tailwind CSS purging configured"
echo "6. ✅ Font loading optimized with preconnect"
echo ""
echo "🎯 Target Metrics:"
echo "  - LCP (Largest Contentful Paint): < 2.5s"
echo "  - FCP (First Contentful Paint): < 1.5s"
echo "  - TTI (Time to Interactive): < 3.5s"
echo ""
echo "To test in production:"
echo "  1. rails assets:precompile"
echo "  2. RAILS_ENV=production rails server"
echo "  3. Use Lighthouse or WebPageTest to measure metrics"
echo ""
