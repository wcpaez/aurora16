# Implementation Plan

- [x] 1. Update localization files with Neo-Academia content
  - Add Spanish translations for all landing page sections in `config/locales/es.yml`
  - Add English translations for all landing page sections in `config/locales/en.yml`
  - Include hero, features, workflow, trust, and CTA content
  - _Requirements: 1.1, 4.1, 4.2, 5.1, 6.1, 7.1, 8.1_

- [x] 2. Create header/navigation component
  - [x] 2.1 Implement sticky header with institutional styling
    - Create header section with `sticky top-0 z-40` positioning
    - Apply white background with backdrop blur and slate-200 border
    - Use max-w-7xl container with responsive padding
    - _Requirements: 1.1, 1.2, 1.3, 1.4, 1.5_

  - [x] 2.2 Build logo component with slate-900 background
    - Create square logo container with slate-900 background
    - Add white "A" in serif font
    - Include "Aurora16" text with subtitle
    - _Requirements: 1.1, 1.2, 4.1_

  - [x] 2.3 Add navigation links with responsive behavior
    - Create navigation menu with slate-700 links
    - Add hover underline effects
    - Hide on mobile, show on desktop (md:flex)
    - _Requirements: 1.1, 9.1, 9.3_

  - [x] 2.4 Implement primary CTA button in header
    - Add "Solicitar demo" button with black styling
    - Include ArrowRight icon
    - Use button_classes helper with variant: :primary
    - _Requirements: 1.2, 8.1, 8.5_

- [x] 3. Build hero section with two-column layout
  - [x] 3.1 Create hero section structure
    - Set up white background with py-24 spacing
    - Create two-column grid (md:grid-cols-2) with gap-16
    - Use max-w-7xl container
    - _Requirements: 1.1, 1.3, 4.5, 9.1, 9.3_

  - [x] 3.2 Implement editorial content column (left)
    - Add pill badge component with institutional styling
    - Create serif title (4xl/5xl) with italic accent line
    - Add body text with slate-600 color and leading-relaxed
    - Include two CTA buttons (primary black, secondary outline)
    - Add feature list with CheckCircle icons
    - Apply fade-up animation to container
    - _Requirements: 1.1, 1.2, 1.3, 4.1, 4.2, 4.4, 4.5, 8.1, 8.2_

  - [x] 3.3 Integrate AI Insight Panel component (right)
    - Render `components/ai/insight_panel` partial
    - Pass AI suggestions array from localization
    - Include purple "Aplicar optimización" button with Sparkles icon
    - Ensure glow spot is present (only glow on page)
    - Apply fade-up animation with slight delay
    - _Requirements: 2.1, 2.2, 2.3, 2.4, 2.5, 3.1, 3.3_

- [x] 4. Create features section with institutional capabilities
  - [x] 4.1 Build features section structure
    - Set up white background with py-16 spacing
    - Create centered header with serif title and slate-600 subtitle
    - Use max-w-7xl container
    - _Requirements: 1.1, 1.3, 4.1, 4.5, 5.1_

  - [x] 4.2 Implement feature card grid
    - Create 3-column grid (lg:grid-cols-3) with gap-6
    - Make responsive (1 column on mobile)
    - _Requirements: 5.1, 9.1, 9.3_

  - [x] 4.3 Build feature cards with Flat 2.0 styling
    - Create card with border-slate-200, bg-white, shadow-sm
    - Add slate-colored icon container with rounded-lg background
    - Include serif title (lg, semibold)
    - Add slate-600 description (sm, leading-relaxed)
    - Apply fade-up animation to each card
    - _Requirements: 1.4, 1.5, 3.1, 3.4, 4.1, 4.2, 4.5, 5.2, 5.3, 5.4, 5.5_

  - [x] 4.4 Add three institutional features
    - "Sílabos estandarizados" with BookOpen icon
    - "Calidad educativa" with GraduationCap icon
    - "Unidades didácticas" with LayoutTemplate icon
    - _Requirements: 5.3, 5.4_

- [ ] 5. Implement workflow section with process steps
  - [ ] 5.1 Create workflow section structure
    - Set up slate-50 background with border-y slate-200
    - Create two-column grid with gap-10
    - Use py-16 spacing and max-w-7xl container
    - _Requirements: 1.3, 1.5, 4.5, 6.1, 6.3, 6.5_

  - [ ] 5.2 Build process steps column (left)
    - Add serif title (2xl/3xl)
    - Create numbered ordered list with 4 steps
    - Style each step with bold title and slate-700 description
    - _Requirements: 4.1, 4.2, 4.3, 6.1, 6.4_

  - [ ] 5.3 Create AI example card (right)
    - Build white card with slate-200 border and shadow-sm
    - Add example AI suggestions text
    - Include purple "Aplicar sugerencias" button with Sparkles icon
    - Apply AI button shadow effect
    - _Requirements: 2.1, 2.5, 6.2, 6.3, 8.4_

- [ ] 6. Build trust section with institutional pillars
  - [ ] 6.1 Create trust section structure
    - Set up white background with py-16 spacing
    - Create centered header with serif title and subtitle
    - Use max-w-7xl container
    - _Requirements: 1.1, 1.3, 4.1, 4.5, 7.1_

  - [ ] 6.2 Implement trust card grid
    - Create 3-column grid (md:grid-cols-3) with gap-6
    - Make responsive (1 column on mobile)
    - _Requirements: 7.1, 9.1, 9.3_

  - [ ] 6.3 Build trust cards with consistent styling
    - Use same card styling as feature cards
    - Add slate-colored icons (ShieldCheck, Building2, FileCheck2)
    - Include serif title and slate-600 description
    - Apply fade-up animation to each card
    - _Requirements: 1.4, 1.5, 3.1, 3.4, 4.1, 4.2, 7.2, 7.3, 7.4, 7.5_

  - [ ] 6.4 Add three trust pillars
    - "Cumplimiento" with ShieldCheck icon
    - "Gobernanza" with Building2 icon
    - "Acreditación" with FileCheck2 icon
    - _Requirements: 7.1, 7.2, 7.3_

- [ ] 7. Create CTA section with gradient background
  - [ ] 7.1 Build CTA section structure
    - Set up white background with py-16 spacing
    - Create rounded-2xl container with gradient background
    - Apply border-slate-200 and padding (p-8 md:p-10)
    - _Requirements: 1.3, 1.4, 1.5, 4.5, 8.3_

  - [ ] 7.2 Implement CTA content layout
    - Create 3-column grid (md:grid-cols-3)
    - Allocate 2 columns for text, 1 for button
    - Add serif title (2xl/3xl) and slate-600 description
    - Include black CTA button with ArrowRight icon
    - _Requirements: 4.1, 4.2, 8.1, 8.3, 8.5, 9.1, 9.3_

- [ ] 8. Update footer with institutional styling
  - [ ] 8.1 Modify existing footer component
    - Ensure white background with border-t slate-200
    - Use flex layout with space-between
    - Add logo with "Aurora16 · Neo-Academia Institucional" text
    - Include navigation links (Features, Flujo, Confianza, Demo)
    - Apply slate-600 text color with hover effects
    - _Requirements: 1.1, 1.2, 1.3, 1.5, 4.2_

- [ ] 9. Add fade-up animation styles
  - [ ] 9.1 Create animation CSS in Tailwind config
    - Define fade-up keyframes with 0.45s duration
    - Use cubic-bezier(0.22, 1, 0.36, 1) easing
    - Add prefers-reduced-motion support to disable animations
    - _Requirements: 3.1, 3.2, 3.3, 3.4_

  - [ ] 9.2 Apply animation classes to components
    - Add animate-fade-up to hero editorial content
    - Add animate-fade-up to AI insight panel with delay
    - Add animate-fade-up to feature cards
    - Add animate-fade-up to trust cards
    - _Requirements: 3.1, 3.4, 5.5, 7.5_

- [ ] 10. Implement responsive behavior
  - [ ] 10.1 Test and adjust mobile layouts
    - Verify single-column stacking on mobile
    - Check typography size adjustments
    - Test touch-friendly button sizes
    - Ensure navigation collapses appropriately
    - _Requirements: 9.1, 9.2, 9.3, 9.4, 9.5_

  - [ ] 10.2 Test and adjust tablet layouts
    - Verify grid transitions at md breakpoint
    - Check spacing and padding adjustments
    - Test two-column layouts
    - _Requirements: 9.1, 9.3, 9.5_

  - [ ] 10.3 Test and adjust desktop layouts
    - Verify three-column grids display correctly
    - Check max-width containers center properly
    - Test hero two-column layout
    - _Requirements: 9.1, 9.3, 9.5_

- [ ] 11. Ensure accessibility compliance
  - [ ] 11.1 Add semantic HTML structure
    - Use proper heading hierarchy (h1, h2, h3)
    - Add section landmarks
    - Include descriptive alt text for icons
    - _Requirements: 10.3, 10.4_

  - [ ] 11.2 Implement focus states
    - Add visible focus rings to all interactive elements
    - Use slate-900 focus ring for institutional buttons
    - Use purple focus ring for AI buttons
    - _Requirements: 10.2_

  - [ ] 11.3 Verify contrast ratios
    - Test slate-900 on white (primary buttons)
    - Test purple on white (AI buttons)
    - Test slate-600 on white (body text)
    - Ensure all combinations meet WCAG AA standards
    - _Requirements: 10.1_

  - [ ] 11.4 Support keyboard navigation
    - Test tab order follows logical flow
    - Verify Enter/Space activate buttons
    - Ensure all interactive elements are keyboard accessible
    - _Requirements: 10.5_

- [ ] 12. Performance optimization
  - [ ] 12.1 Optimize images
    - Convert hero image to WebP with fallback
    - Add appropriate width/height attributes
    - Use loading="lazy" for below-fold images
    - _Requirements: 9.1, 9.5_

  - [ ] 12.2 Optimize CSS delivery
    - Ensure Tailwind purges unused classes
    - Verify critical CSS is inlined
    - Test page load metrics (LCP < 2.5s)
    - _Requirements: 9.1, 9.5_

- [ ] 13. Cross-browser testing
  - [ ] 13.1 Test in major browsers
    - Verify layout in Chrome, Firefox, Safari, Edge
    - Check animation performance
    - Test backdrop-blur support with fallbacks
    - _Requirements: 9.1, 9.5_

  - [ ] 13.2 Test reduced motion preference
    - Verify animations disabled with prefers-reduced-motion
    - Test in browser settings
    - Ensure page remains functional without animations
    - _Requirements: 3.2, 3.4_
