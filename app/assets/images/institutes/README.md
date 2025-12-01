# Institute Logo Images

This directory contains optimized logos for educational institutes using Aurora16.

## Image Specifications

### Requirements (from SEO optimization spec)
- **Maximum dimensions**: 200×200 pixels
- **Format**: WebP (primary) with PNG fallback
- **WebP quality**: 85
- **Naming convention**: `[institute-slug].webp` and `[institute-slug].png`

### Current Institutes

#### I.E.S.T.P. Jaime Cerrón Palomino
- **Files needed**:
  - `jaime-cerron-palomino.webp` (200×200px, quality 85)
  - `jaime-cerron-palomino.png` (200×200px, fallback)
- **Alt text**: "Logo del Instituto de Educación Superior Tecnológico Público Jaime Cerrón Palomino – Chongos Bajo, Chupaca"
- **Location**: Chongos Bajo, Chupaca

## Image Optimization Process

To optimize institute logos:

1. **Resize**: Scale logo to maximum 200×200 pixels (maintain aspect ratio)
2. **Convert to WebP**: Use quality 85
   ```bash
   cwebp -q 85 input.png -o output.webp
   ```
3. **Keep PNG**: Maintain PNG version as fallback
4. **Verify dimensions**: Ensure width and height don't exceed 200px

## Adding New Institutes

When adding a new institute:

1. Obtain the official institute logo
2. Resize to 200×200px maximum
3. Create both WebP and PNG versions
4. Add translation keys to `config/locales/es.yml`:
   ```yaml
   landing:
     institutes:
       [institute_slug]:
         name: "Full Institute Name"
         short_name: "Short Name"
         location: "City, Region"
         alt_text: "Logo del [Full Institute Name] – [Location]"
         card_heading: "[Short Name] – Planificación con Aurora16"
   ```
5. Update the landing page view to include the new institute card

## Placeholder Images

Currently, placeholder images are used. Replace these with actual optimized institute logos before production deployment.
