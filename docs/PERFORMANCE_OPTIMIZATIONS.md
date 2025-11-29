# Performance Optimizations - Aurora16 Landing Page

This document describes the performance optimizations implemented for the Aurora16 landing page to achieve optimal loading times and user experience.

## Image Optimization

### WebP Format with Fallbacks
All images have been converted to WebP format with PNG/JPG fallbacks for browser compatibility:

- **icon.png** → **icon.webp** (47% size reduction: 8.1K → 4.3K)
- **logo.png** → **logo.webp** (44% size reduction: 9.1K → 5.1K)
- **og-image.jpg** → **og-image.webp** (66% size reduction: 25K → 8.4K)

### Implementation
Images are served using the `optimized_image_tag` helper which generates a `<picture>` element:

```erb
<%= optimized_image_tag 'logo.png', 
    alt: 'Aurora16', 
    width: 40, 
    height: 40, 
    loading: 'eager' %>
```

This generates:
```html
<picture>
  <source srcset="/assets/logo.webp" type="image/webp">
  <img src="/assets/logo.png" alt="Aurora16" width="40" height="40" loading="eager">
</picture>
```

### Width and Height Attributes
All images include explicit `width` and `height` attributes to prevent Cumulative Layout Shift (CLS):
- Prevents page reflow when images load
- Improves Core Web Vitals scores
- Better user experience

### Lazy Loading
Images below the fold use `loading="lazy"` attribute:
- Above-the-fold images: `loading="eager"` (logo, hero sphere)
- Below-the-fold images: `loading="lazy"` (institute logos, testimonials)

## CSS Optimization

### Critical CSS Inlining
Critical CSS for above-the-fold content is inlined in the `<head>` to eliminate render-blocking:

**File:** `app/views/shared/_critical_css.html.erb`

Includes essential styles for:
- Header/navigation
- Hero section
- Typography
- Layout utilities
- Animations

**Benefits:**
- Faster First Contentful Paint (FCP)
- Eliminates render-blocking CSS for initial view
- Improves perceived performance

### Tailwind CSS Purging
Tailwind is configured to purge unused CSS classes in production:

**File:** `config/tailwind.config.js`

```javascript
content: [
  './app/views/**/*.html.erb',
  './app/helpers/**/*.rb',
  './app/assets/stylesheets/**/*.css',
  './app/javascript/**/*.js',
  './app/components/**/*.rb',
  './app/components/**/*.html.erb'
]
```

**Benefits:**
- Dramatically reduces CSS file size in production
- Only includes classes actually used in the application
- Faster download and parse times

### Font Loading Optimization
Google Fonts are loaded asynchronously with preconnect hints:

```html
<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link href="..." rel="stylesheet" media="print" onload="this.media='all'">
```

**Benefits:**
- Non-blocking font loading
- Faster initial page render
- Preconnect establishes early connection to font servers

## Performance Targets

### Core Web Vitals
- **LCP (Largest Contentful Paint):** < 2.5s
- **FCP (First Contentful Paint):** < 1.5s
- **TTI (Time to Interactive):** < 3.5s
- **CLS (Cumulative Layout Shift):** < 0.1

### Optimization Results
- **Image size reduction:** 45-66% with WebP
- **CSS delivery:** Critical CSS inlined, full CSS loaded asynchronously
- **Layout stability:** Width/height attributes prevent CLS
- **Resource loading:** Optimized with preconnect and lazy loading

## Testing Performance

### Development Testing
Run the performance check script:
```bash
./script/performance_check.sh
```

### Production Testing
1. Compile assets:
   ```bash
   rails assets:precompile
   ```

2. Start production server:
   ```bash
   RAILS_ENV=production rails server
   ```

3. Test with tools:
   - **Lighthouse** (Chrome DevTools)
   - **WebPageTest** (https://webpagetest.org)
   - **PageSpeed Insights** (https://pagespeed.web.dev)

## Browser Support

### WebP Support
- Chrome 23+
- Firefox 65+
- Safari 14+
- Edge 18+

Fallback to PNG/JPG for older browsers via `<picture>` element.

### Critical CSS
Works in all modern browsers. Older browsers simply load the full CSS file.

### Lazy Loading
Native `loading="lazy"` supported in:
- Chrome 77+
- Firefox 75+
- Safari 15.4+
- Edge 79+

Older browsers load all images immediately (graceful degradation).

## Maintenance

### Adding New Images
1. Add original image to `app/assets/images/`
2. Convert to WebP:
   ```bash
   convert app/assets/images/image.png -quality 85 app/assets/images/image.webp
   ```
3. Use `optimized_image_tag` helper with width/height attributes
4. Set `loading="lazy"` for below-fold images

### Updating Critical CSS
1. Edit `app/views/shared/_critical_css.html.erb`
2. Include only styles needed for above-the-fold content
3. Keep file size minimal (< 14KB recommended)

### Monitoring Performance
- Set up Real User Monitoring (RUM) in production
- Track Core Web Vitals in Google Search Console
- Run regular Lighthouse audits
- Monitor asset sizes after deployments

## References

- [Web.dev - Optimize Images](https://web.dev/fast/#optimize-your-images)
- [Web.dev - Critical CSS](https://web.dev/extract-critical-css/)
- [Tailwind CSS - Optimizing for Production](https://tailwindcss.com/docs/optimizing-for-production)
- [Core Web Vitals](https://web.dev/vitals/)
