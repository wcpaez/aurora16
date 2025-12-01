# Testimonial Avatar Images

This directory contains avatar images for teacher testimonials on the landing page.

## Image Specifications

- **Dimensions**: 128×128 pixels (exact)
- **Format**: WebP (primary) with PNG fallback
- **Quality**: 80 (WebP compression)
- **Purpose**: Display teacher avatars in testimonials section

## Files

- `avatar-1.png` / `avatar-1.webp` - Prof. María González (Producción Agropecuaria)
- `avatar-2.png` / `avatar-2.webp` - Prof. Carlos Ramírez (Diseño y Programación Web)
- `avatar-3.png` / `avatar-3.webp` - Prof. Ana Torres (IESTP JCP)

## Usage

Images are referenced in `app/views/pages/home.html.erb` in the testimonials section with:
- Descriptive alt text from i18n: `landing.testimonials.avatar_alt`
- Width and height attributes: `width="128" height="128"`
- Lazy loading: `loading="lazy"`
- Circular display: `class="rounded-full"`

## Optimization

These are placeholder images created with ImageMagick. Replace with actual teacher photos when available, ensuring:
1. Images are resized to exactly 128×128 pixels
2. WebP format is used for optimal file size
3. PNG fallback is maintained for compatibility
4. Quality setting of 80 is used for WebP conversion
