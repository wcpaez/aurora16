# Design Document

## Overview

La animación de Aura es una experiencia interactiva que transforma la esfera lila de un elemento visual estático en un agente guía dinámico que acompaña al usuario a través de la landing page de Aurora16. Aura representa la inteligencia artificial asistente y su comportamiento debe comunicar presencia, acompañamiento y fluidez.

### Design Goals

1. **Presencia Continua**: Aura nunca desaparece, siempre está presente acompañando al usuario
2. **Transiciones Fluidas**: Todos los cambios de estado son suaves y naturales, sin saltos ni cortes
3. **Comportamiento Bidireccional**: Aura responde coherentemente al scroll en ambas direcciones
4. **Identidad Visual Consistente**: El color lila/morado y el estilo de Aura se mantienen en todos los estados
5. **No Intrusiva**: Aura acompaña sin obstruir contenido importante
6. **Accesible**: Respeta preferencias de movimiento reducido del usuario
7. **Responsive**: Se adapta apropiadamente a diferentes tamaños de pantalla

### Key Principles

- **Aura es un agente, no un adorno**: Cada movimiento debe sentirse intencional y con propósito
- **Acompañamiento, no distracción**: Las animaciones son sutiles y elegantes
- **Coherencia espacial**: Aura se mueve de forma lógica entre posiciones, nunca teletransportándose
- **Feedback visual**: Los estados de acoplamiento tienen micro-interacciones que confirman la acción

## Architecture

### State Machine

Aura opera como una máquina de estados con 4 estados principales y transiciones bidireccionales:

```

┌─────────────────────────────────────────────────────────────┐
│                    AURA STATE MACHINE                       │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│   [hero-docked]                                            │
│        ↓ scroll down (Hero < 40% visible)                 │
│        ↑ scroll up (Hero > 60% visible)                   │
│   [guide-floating]                                         │
│        ↓ scroll down (CTA Final 50% visible)              │
│        ↑ scroll up (CTA Final not visible)                │
│   [cta-docked]                                             │
│        ↓ scroll down (Footer 30% visible)                 │
│        ↑ scroll up (Footer not visible)                   │
│   [footer-docked]                                          │
│                                                             │
└─────────────────────────────────────────────────────────────┘
```

### State Definitions

#### 1. hero-docked
- **Position**: Centered above Hero title, relative positioning
- **Size**: Large (100% scale, original size)
- **Animation**: Very subtle pulse/float (2-3px, 6s cycle)
- **Shadow**: Emphasized shadow beneath to suggest "resting"
- **Trigger to exit**: User scrolls down, Hero < 40% visible

#### 2. guide-floating
- **Position**: Fixed at left: 2rem, top: 25vh
- **Size**: Medium (60-70% of hero-docked size)
- **Animation**: Smooth vertical float (4-6px, 4-6s cycle)
- **Shadow**: Soft shadow, less emphasized
- **Trigger to exit**: CTA Final 50% visible OR Hero > 60% visible

#### 3. cta-docked
- **Position**: Relative within CTA Final section
- **Size**: Small (consistent with CTA design)
- **Animation**: None (static, docked)
- **Shadow**: Soft shadow
- **Trigger to exit**: Footer 30% visible OR CTA Final not visible

#### 4. footer-docked
- **Position**: Relative, below Aurora16 logo in footer
- **Size**: Small (same as cta-docked)
- **Animation**: None (static, final resting state)
- **Shadow**: Soft shadow
- **Additional**: Text greeting appears next to Aura


### Transition Specifications

#### Transition: hero-docked → guide-floating (Undocking)

**Duration**: 600-800ms total
**Trigger**: Hero section < 40% visible on scroll down

**Step 1 (0-250ms): "Release"**
- Transform: translateY(-10px to -12px)
- Scale: 1.0 → 1.05 → 1.0
- Shadow: Emphasized → Soft (opacity transition)
- Easing: cubic-bezier(0.22, 1, 0.36, 1)

**Step 2 (250-700ms): "Move to guide position"**
- Position: relative → fixed
- Transform: translate from center to (left: 2rem, top: 25vh)
- Scale: 1.0 → 0.6-0.7
- Easing: cubic-bezier(0.22, 1, 0.36, 1)

**Optional**: Tooltip "Te acompaño en el recorrido" fades in at 500ms, fades out at 2500ms

#### Transition: guide-floating → cta-docked

**Duration**: 400-600ms
**Trigger**: CTA Final section 50% visible on scroll down

- Position: fixed (left: 2rem, top: 25vh) → relative (within CTA Final)
- Transform: Smooth movement to CTA slot position
- Scale: 0.6-0.7 → small size (consistent with CTA design)
- Micro-bounce on arrival: scale 1.0 → 1.05 → 1.0 (150ms)
- Floating animation: Gradually stops during transition
- Easing: cubic-bezier(0.22, 1, 0.36, 1)

#### Transition: cta-docked → footer-docked

**Duration**: 300-500ms
**Trigger**: Footer section 30-40% visible on scroll down

- Position: relative (CTA Final) → relative (Footer, below logo)
- Transform: Smooth movement to footer slot
- Scale: Maintains small size
- No bounce (final resting state)
- Easing: cubic-bezier(0.22, 1, 0.36, 1)
- Text greeting: Fades in 200ms after Aura arrives

#### Reverse Transitions (Scroll Up)

All reverse transitions use the same animations in reverse:
- **footer-docked → cta-docked**: Same as forward but reversed
- **cta-docked → guide-floating**: Same as forward but reversed, floating animation resumes
- **guide-floating → hero-docked**: Reverse of undocking animation

**Critical**: Aura never disappears during transitions. Position interpolation is continuous.


## Components and Interfaces

### 1. Aura Component (Main Sphere)

**Purpose**: Render the purple sphere with consistent visual identity across all states

**Visual Design**:
- Color: Purple/lilac gradient (#8627e5 as base)
- Glow: Soft purple glow (shadow with purple tint)
- Shape: Perfect circle with gradient
- Rendering: CSS with possible SVG or Canvas for 3D effect

**Implementation**:
```erb
<!-- app/views/components/aura/_sphere.html.erb -->
<div id="aura-sphere" 
     class="aura-sphere" 
     data-controller="aura-animation"
     data-aura-animation-state-value="hero-docked"
     role="img"
     aria-label="Aura, tu asistente de inteligencia artificial">
  <div class="aura-sphere__inner">
    <div class="aura-sphere__gradient"></div>
    <div class="aura-sphere__glow"></div>
  </div>
</div>
```

**CSS Classes by State**:
- `.aura-sphere--hero-docked`: Large size, centered, subtle pulse
- `.aura-sphere--guide-floating`: Medium size, fixed left, floating animation
- `.aura-sphere--cta-docked`: Small size, relative position, no animation
- `.aura-sphere--footer-docked`: Small size, relative position, no animation

**CSS Variables**:
```css
:root {
  --aura-color-primary: #8627e5;
  --aura-color-glow: rgba(134, 39, 229, 0.4);
  --aura-size-large: 200px;
  --aura-size-medium: 120px;
  --aura-size-small: 80px;
  --aura-transition-fast: 250ms;
  --aura-transition-medium: 500ms;
  --aura-transition-slow: 800ms;
  --aura-easing: cubic-bezier(0.22, 1, 0.36, 1);
}
```

### 2. Aura Animation Controller (Stimulus)

**Purpose**: Manage state transitions and scroll-based triggers

**Controller**: `app/javascript/controllers/aura_animation_controller.js`

**Responsibilities**:
- Track current state
- Listen to scroll events (throttled)
- Calculate section visibility percentages
- Trigger state transitions
- Apply appropriate CSS classes
- Handle reduced motion preferences

**Key Methods**:
```javascript
class AuraAnimationController extends Controller {
  static values = {
    state: String // Current state: hero-docked, guide-floating, cta-docked, footer-docked
  }
  
  connect() {
    // Initialize scroll listener
    // Check reduced motion preference
    // Set initial state
  }
  
  onScroll(event) {
    // Throttled scroll handler
    // Calculate section visibility
    // Determine if state transition needed
  }
  
  transitionTo(newState) {
    // Execute transition animation
    // Update state value
    // Apply new CSS classes
  }
  
  // State-specific methods
  undockFromHero()
  dockToGuide()
  dockToCTA()
  dockToFooter()
  
  // Reverse transitions
  undockFromFooter()
  undockFromCTA()
  undockFromGuide()
  dockToHero()
}
```


### 3. Scroll Observer Utility

**Purpose**: Efficiently track section visibility without performance issues

**Implementation**: Intersection Observer API

```javascript
// app/javascript/utilities/aura_scroll_observer.js

export class AuraScrollObserver {
  constructor(controller) {
    this.controller = controller;
    this.sections = {
      hero: document.querySelector('#hero-section'),
      ctaFinal: document.querySelector('#cta-final-section'),
      footer: document.querySelector('#footer-section')
    };
    
    this.setupObservers();
  }
  
  setupObservers() {
    // Create Intersection Observers for each key section
    // Thresholds: [0, 0.3, 0.4, 0.5, 0.6, 0.7, 1.0]
    
    this.heroObserver = new IntersectionObserver(
      (entries) => this.handleHeroVisibility(entries),
      { threshold: [0, 0.4, 0.6, 1.0] }
    );
    
    this.ctaObserver = new IntersectionObserver(
      (entries) => this.handleCTAVisibility(entries),
      { threshold: [0, 0.5, 1.0] }
    );
    
    this.footerObserver = new IntersectionObserver(
      (entries) => this.handleFooterVisibility(entries),
      { threshold: [0, 0.3, 1.0] }
    );
    
    // Observe sections
    this.heroObserver.observe(this.sections.hero);
    this.ctaObserver.observe(this.sections.ctaFinal);
    this.footerObserver.observe(this.sections.footer);
  }
  
  handleHeroVisibility(entries) {
    // Notify controller of Hero visibility changes
  }
  
  handleCTAVisibility(entries) {
    // Notify controller of CTA visibility changes
  }
  
  handleFooterVisibility(entries) {
    // Notify controller of Footer visibility changes
  }
  
  disconnect() {
    // Clean up observers
  }
}
```

### 4. Tooltip Component

**Purpose**: Display "Te acompaño en el recorrido" message during undocking

**Implementation**:
```erb
<!-- app/views/components/aura/_tooltip.html.erb -->
<div class="aura-tooltip" 
     data-aura-animation-target="tooltip"
     role="tooltip">
  <%= t('landing.aura.tooltip') %>
</div>
```

**CSS**:
```css
.aura-tooltip {
  position: absolute;
  left: calc(100% + 1rem);
  top: 50%;
  transform: translateY(-50%);
  background: rgba(15, 23, 42, 0.9);
  color: white;
  padding: 0.5rem 1rem;
  border-radius: 0.5rem;
  font-size: 0.875rem;
  white-space: nowrap;
  opacity: 0;
  pointer-events: none;
  transition: opacity 300ms ease;
}

.aura-tooltip--visible {
  opacity: 1;
}
```

### 5. Footer Greeting Component

**Purpose**: Display "Hola, soy Aura" message in footer

**Implementation**:
```erb
<!-- app/views/components/aura/_greeting.html.erb -->
<div class="aura-greeting" 
     data-aura-animation-target="greeting">
  <p class="aura-greeting__primary">
    <%= t('landing.aura.greeting.primary') %>
  </p>
  <p class="aura-greeting__secondary">
    <%= t('landing.aura.greeting.secondary') %>
  </p>
</div>
```

**CSS**:
```css
.aura-greeting {
  opacity: 0;
  transform: translateY(10px);
  transition: opacity 400ms ease, transform 400ms ease;
}

.aura-greeting--visible {
  opacity: 1;
  transform: translateY(0);
}

.aura-greeting__primary {
  font-size: 1rem;
  font-weight: 600;
  color: var(--color-slate-900);
  margin-bottom: 0.25rem;
}

.aura-greeting__secondary {
  font-size: 0.875rem;
  color: var(--color-slate-600);
}
```


## Data Models

### State Management

```javascript
// State object structure
const auraState = {
  current: 'hero-docked', // Current state
  previous: null,         // Previous state (for transitions)
  isTransitioning: false, // Lock during transitions
  
  // Section visibility tracking
  sections: {
    hero: { visible: true, ratio: 1.0 },
    ctaFinal: { visible: false, ratio: 0 },
    footer: { visible: false, ratio: 0 }
  },
  
  // User preferences
  prefersReducedMotion: false,
  isMobile: false,
  
  // Position tracking (for smooth transitions)
  position: {
    x: 0,
    y: 0,
    scale: 1.0
  }
};
```

### Localization Keys

```yaml
# config/locales/es.yml
es:
  landing:
    aura:
      tooltip: "Te acompaño en el recorrido"
      greeting:
        primary: "Hola, soy Aura."
        secondary: "Estoy aquí para ayudarte a planificar mejor tus cursos."
      aria_label: "Aura, tu asistente de inteligencia artificial"
```

```yaml
# config/locales/en.yml
en:
  landing:
    aura:
      tooltip: "I'll accompany you on this journey"
      greeting:
        primary: "Hello, I'm Aura."
        secondary: "I'm here to help you plan your courses better."
      aria_label: "Aura, your artificial intelligence assistant"
```

## CSS Architecture

### Base Styles

```css
/* app/assets/stylesheets/components/aura_sphere.css */

.aura-sphere {
  position: relative;
  width: var(--aura-size-large);
  height: var(--aura-size-large);
  transition: all var(--aura-transition-medium) var(--aura-easing);
  will-change: transform, opacity;
}

.aura-sphere__inner {
  position: relative;
  width: 100%;
  height: 100%;
  border-radius: 50%;
  overflow: hidden;
}

.aura-sphere__gradient {
  position: absolute;
  inset: 0;
  background: radial-gradient(
    circle at 30% 30%,
    #a855f7 0%,
    #8627e5 50%,
    #6b21a8 100%
  );
  border-radius: 50%;
}

.aura-sphere__glow {
  position: absolute;
  inset: -20%;
  background: radial-gradient(
    circle,
    var(--aura-color-glow) 0%,
    transparent 70%
  );
  filter: blur(20px);
  opacity: 0.6;
  animation: aura-glow-pulse 4s ease-in-out infinite;
}

/* State: hero-docked */
.aura-sphere--hero-docked {
  width: var(--aura-size-large);
  height: var(--aura-size-large);
  position: relative;
  margin: 0 auto 2rem;
  animation: aura-float-subtle 6s ease-in-out infinite;
  filter: drop-shadow(0 10px 30px rgba(134, 39, 229, 0.3));
}

/* State: guide-floating */
.aura-sphere--guide-floating {
  width: var(--aura-size-medium);
  height: var(--aura-size-medium);
  position: fixed;
  left: 2rem;
  top: 25vh;
  z-index: 40;
  animation: aura-float-guide 5s ease-in-out infinite;
  filter: drop-shadow(0 4px 12px rgba(134, 39, 229, 0.2));
}

/* State: cta-docked */
.aura-sphere--cta-docked {
  width: var(--aura-size-small);
  height: var(--aura-size-small);
  position: relative;
  animation: none;
  filter: drop-shadow(0 2px 8px rgba(134, 39, 229, 0.15));
}

/* State: footer-docked */
.aura-sphere--footer-docked {
  width: var(--aura-size-small);
  height: var(--aura-size-small);
  position: relative;
  animation: none;
  filter: drop-shadow(0 2px 8px rgba(134, 39, 229, 0.15));
}
```


### Animations

```css
/* Subtle floating for hero-docked state */
@keyframes aura-float-subtle {
  0%, 100% {
    transform: translateY(0px);
  }
  50% {
    transform: translateY(-3px);
  }
}

/* Floating for guide-floating state */
@keyframes aura-float-guide {
  0%, 100% {
    transform: translateY(0px);
  }
  50% {
    transform: translateY(-5px);
  }
}

/* Glow pulse */
@keyframes aura-glow-pulse {
  0%, 100% {
    opacity: 0.6;
  }
  50% {
    opacity: 0.8;
  }
}

/* Undocking animation (applied via JS) */
@keyframes aura-undock-release {
  0% {
    transform: translateY(0) scale(1);
  }
  50% {
    transform: translateY(-12px) scale(1.05);
  }
  100% {
    transform: translateY(-12px) scale(1);
  }
}

/* Docking bounce (applied via JS) */
@keyframes aura-dock-bounce {
  0% {
    transform: scale(1);
  }
  50% {
    transform: scale(1.05);
  }
  100% {
    transform: scale(1);
  }
}
```

### Responsive Styles

```css
/* Mobile adjustments */
@media (max-width: 640px) {
  .aura-sphere--hero-docked {
    width: calc(var(--aura-size-large) * 0.7);
    height: calc(var(--aura-size-large) * 0.7);
  }
  
  .aura-sphere--guide-floating {
    width: calc(var(--aura-size-medium) * 0.7);
    height: calc(var(--aura-size-medium) * 0.7);
    left: 1rem;
    top: 20vh;
  }
  
  .aura-sphere--cta-docked,
  .aura-sphere--footer-docked {
    width: calc(var(--aura-size-small) * 0.8);
    height: calc(var(--aura-size-small) * 0.8);
  }
  
  /* Optional: disable guide mode on very small screens */
  @media (max-width: 480px) {
    .aura-sphere--guide-floating {
      display: none;
    }
  }
}
```

### Reduced Motion

```css
/* Respect prefers-reduced-motion */
@media (prefers-reduced-motion: reduce) {
  .aura-sphere {
    animation: none !important;
    transition: opacity 300ms ease, transform 300ms ease;
  }
  
  .aura-sphere__glow {
    animation: none;
    opacity: 0.6;
  }
  
  /* Simplified transitions */
  .aura-sphere--hero-docked,
  .aura-sphere--guide-floating,
  .aura-sphere--cta-docked,
  .aura-sphere--footer-docked {
    animation: none;
  }
}
```


## Integration with Landing Page

### HTML Structure Modifications

#### Hero Section
```erb
<!-- app/views/home/index.html.erb -->
<section id="hero-section" class="hero-section">
  <!-- Aura sphere in hero-docked state -->
  <%= render "components/aura/sphere" %>
  
  <h1 class="hero-title">
    <%= t('landing.hero.title') %>
  </h1>
  <!-- Rest of hero content -->
</section>
```

#### CTA Final Section
```erb
<section id="cta-final-section" class="cta-final-section">
  <div class="cta-final-content">
    <!-- Slot for Aura when in cta-docked state -->
    <div id="aura-cta-slot" class="aura-slot"></div>
    
    <h2 class="cta-final-title">
      <%= t('landing.cta_final.title') %>
    </h2>
    <!-- Rest of CTA content -->
  </div>
</section>
```

#### Footer Section
```erb
<footer id="footer-section" class="footer-section">
  <div class="footer-content">
    <%= image_tag 'logo-monochrome.svg', class: 'footer-logo' %>
    
    <!-- Slot for Aura when in footer-docked state -->
    <div id="aura-footer-slot" class="aura-slot">
      <!-- Aura greeting will appear here -->
      <%= render "components/aura/greeting" %>
    </div>
    
    <!-- Rest of footer content -->
  </div>
</footer>
```

### Layout Adjustments

#### Content Container
```css
/* Ensure main content doesn't overlap with guide-floating Aura */
.landing-content {
  max-width: 1280px;
  margin: 0 auto;
  padding: 0 2rem;
}

@media (min-width: 1024px) {
  .landing-content {
    /* Add left margin to account for floating Aura */
    margin-left: calc(50% - 640px + 8rem);
    margin-right: auto;
  }
}
```

## Error Handling

### Missing Sections

```javascript
// In AuraAnimationController
connect() {
  // Verify all required sections exist
  const requiredSections = ['hero-section', 'cta-final-section', 'footer-section'];
  const missingSections = requiredSections.filter(id => !document.getElementById(id));
  
  if (missingSections.length > 0) {
    console.warn(`Aura animation: Missing sections: ${missingSections.join(', ')}`);
    // Fallback: Keep Aura in hero-docked state
    this.disableAnimation = true;
    return;
  }
  
  this.initializeAnimation();
}
```

### Intersection Observer Not Supported

```javascript
// Fallback for browsers without Intersection Observer
if (!('IntersectionObserver' in window)) {
  console.warn('Aura animation: IntersectionObserver not supported');
  // Use scroll event listener as fallback
  this.useFallbackScrollListener();
}
```

### Animation Performance Issues

```javascript
// Monitor frame rate and disable animations if performance is poor
let frameCount = 0;
let lastTime = performance.now();

function checkPerformance() {
  frameCount++;
  const currentTime = performance.now();
  
  if (currentTime - lastTime >= 1000) {
    const fps = frameCount;
    frameCount = 0;
    lastTime = currentTime;
    
    if (fps < 30) {
      console.warn('Aura animation: Low FPS detected, simplifying animations');
      document.body.classList.add('aura-low-performance');
    }
  }
  
  requestAnimationFrame(checkPerformance);
}
```


## Testing Strategy

### Unit Tests

**Test File**: `test/javascript/controllers/aura_animation_controller.test.js`

**Test Cases**:
1. **State Initialization**
   - Aura starts in hero-docked state
   - Initial position and size are correct
   - Scroll observer is initialized

2. **State Transitions**
   - hero-docked → guide-floating when Hero < 40% visible
   - guide-floating → cta-docked when CTA 50% visible
   - cta-docked → footer-docked when Footer 30% visible
   - Reverse transitions work correctly

3. **Animation Timing**
   - Undocking animation completes in 600-800ms
   - Other transitions complete in specified durations
   - No overlapping transitions (isTransitioning lock works)

4. **Reduced Motion**
   - Animations disabled when prefers-reduced-motion is true
   - Simplified transitions applied
   - Functionality maintained without animations

5. **Mobile Behavior**
   - Aura scales appropriately on mobile
   - Guide mode disabled on very small screens (optional)
   - Touch interactions don't interfere

### Integration Tests

**Test File**: `test/system/aura_animation_test.rb`

**Test Cases**:
1. **Full Scroll Journey**
   - User scrolls from top to bottom
   - Aura transitions through all states correctly
   - User scrolls back to top
   - Aura returns through all states in reverse

2. **Section Visibility**
   - Aura responds to Hero visibility changes
   - Aura responds to CTA Final visibility changes
   - Aura responds to Footer visibility changes

3. **Visual Consistency**
   - Aura color remains consistent across states
   - No visual glitches during transitions
   - Aura never disappears or jumps

4. **Content Overlap**
   - Aura doesn't cover important text in guide-floating mode
   - Interactive elements remain accessible
   - Layout adjusts correctly for Aura's presence

### Manual Testing Checklist

- [ ] Aura appears correctly in hero-docked state on page load
- [ ] Undocking animation is smooth and natural
- [ ] Tooltip appears during undocking (if implemented)
- [ ] Guide-floating state maintains smooth floating animation
- [ ] Aura doesn't overlap with main content text
- [ ] Transition to CTA Final is smooth with micro-bounce
- [ ] Transition to Footer is smooth
- [ ] Greeting text appears in footer
- [ ] Scroll up reverses all states correctly
- [ ] Aura never disappears during any transition
- [ ] Reduced motion preference is respected
- [ ] Mobile experience is appropriate
- [ ] Works in Chrome, Firefox, Safari, Edge
- [ ] Performance is smooth (60fps target)

### Visual Regression Testing

**Tool**: Percy or similar

**Snapshots**:
1. Hero section with Aura in hero-docked state
2. Mid-page with Aura in guide-floating state
3. CTA Final with Aura in cta-docked state
4. Footer with Aura in footer-docked state and greeting

**Viewports**:
- Desktop: 1920x1080, 1440x900
- Tablet: 768x1024
- Mobile: 375x667, 390x844


## Performance Considerations

### Optimization Strategies

1. **Use CSS Transforms**
   - All position changes use `transform: translate()` instead of `left/top`
   - Scale changes use `transform: scale()`
   - Triggers GPU acceleration for smooth 60fps animations

2. **Will-Change Property**
   - Apply `will-change: transform, opacity` to Aura element
   - Remove after transitions complete to free resources

3. **Throttle Scroll Events**
   - Use Intersection Observer instead of scroll events when possible
   - If scroll events needed, throttle to max 60fps (16ms)

4. **Reduce Paint Operations**
   - Use `contain: layout style paint` on Aura container
   - Minimize reflows by batching DOM reads/writes

5. **Lazy Load Animations**
   - Don't start floating animations until Aura is visible
   - Pause animations when Aura is off-screen

### Performance Budget

- **Animation Frame Rate**: 60fps (16.67ms per frame)
- **Transition Duration**: Max 800ms for any single transition
- **JavaScript Execution**: < 5ms per scroll event
- **Memory Usage**: < 10MB for animation state and observers

### Browser Compatibility

**Minimum Requirements**:
- Chrome 76+ (Intersection Observer v2)
- Firefox 75+
- Safari 12.1+
- Edge 79+

**Fallbacks**:
- Intersection Observer: Use scroll events with throttling
- CSS Custom Properties: Provide static fallback values
- CSS Animations: Provide static positioning

## Accessibility

### Screen Readers

```html
<!-- Aura sphere with proper ARIA attributes -->
<div id="aura-sphere" 
     class="aura-sphere" 
     role="img"
     aria-label="Aura, tu asistente de inteligencia artificial"
     aria-live="polite"
     aria-atomic="true">
  <!-- Sphere content -->
</div>
```

### Keyboard Navigation

- Aura is decorative and doesn't receive keyboard focus
- Aura doesn't interfere with tab order
- All interactive elements remain accessible

### Reduced Motion

- Respect `prefers-reduced-motion: reduce`
- Disable floating animations
- Use simple fade transitions instead of complex movements
- Maintain all functionality

### Color Contrast

- Purple color (#8627e5) is used only for decorative element
- No text relies on Aura for readability
- Greeting text in footer meets WCAG AA standards

## Security Considerations

### XSS Prevention

- All text content uses Rails i18n helpers (auto-escaped)
- No user-generated content in Aura components
- No inline JavaScript in Aura HTML

### Content Security Policy

```ruby
# config/initializers/content_security_policy.rb
Rails.application.config.content_security_policy do |policy|
  # Allow inline styles for Aura animations (if needed)
  policy.style_src :self, :unsafe_inline if Rails.env.development?
end
```

## Deployment Considerations

### Asset Pipeline

- Aura CSS in `app/assets/stylesheets/components/aura_sphere.css`
- Aura JS controller in `app/javascript/controllers/aura_animation_controller.js`
- Both compiled and minified in production

### CDN Considerations

- Aura assets are static and cacheable
- Use cache busting with asset fingerprinting
- No external dependencies required

### Feature Flags

```ruby
# config/initializers/feature_flags.rb
AURA_ANIMATION_ENABLED = ENV.fetch('AURA_ANIMATION_ENABLED', 'true') == 'true'
```

```erb
<!-- In landing page view -->
<% if AURA_ANIMATION_ENABLED %>
  <%= render "components/aura/sphere" %>
<% end %>
```


## Implementation Notes

### Development Workflow

1. **Phase 1: Static Sphere**
   - Create Aura sphere component with purple gradient
   - Implement hero-docked state styling
   - Verify visual design matches specifications

2. **Phase 2: State Machine**
   - Implement Stimulus controller with state management
   - Add all 4 state CSS classes
   - Test state transitions manually (via console)

3. **Phase 3: Scroll Detection**
   - Implement Intersection Observer for section visibility
   - Connect scroll detection to state transitions
   - Test forward scroll (top to bottom)

4. **Phase 4: Reverse Transitions**
   - Implement reverse state transitions
   - Test backward scroll (bottom to top)
   - Ensure Aura never disappears

5. **Phase 5: Animations**
   - Add undocking animation (2-step)
   - Add floating animations for each state
   - Add micro-bounce for docking

6. **Phase 6: Polish**
   - Add tooltip component
   - Add footer greeting
   - Implement reduced motion support
   - Mobile responsive adjustments

7. **Phase 7: Testing & Optimization**
   - Performance testing and optimization
   - Cross-browser testing
   - Accessibility audit
   - Visual regression testing

### Code Organization

```
app/
├── assets/
│   └── stylesheets/
│       └── components/
│           ├── aura_sphere.css
│           ├── aura_tooltip.css
│           └── aura_greeting.css
├── javascript/
│   ├── controllers/
│   │   └── aura_animation_controller.js
│   └── utilities/
│       └── aura_scroll_observer.js
└── views/
    └── components/
        └── aura/
            ├── _sphere.html.erb
            ├── _tooltip.html.erb
            └── _greeting.html.erb

config/
└── locales/
    ├── es.yml (Aura translations)
    └── en.yml (Aura translations)

test/
├── javascript/
│   └── controllers/
│       └── aura_animation_controller.test.js
└── system/
    └── aura_animation_test.rb
```

### Dependencies

**Required**:
- Stimulus (already in Aurora16)
- Tailwind CSS (already in Aurora16)
- Rails i18n (already in Aurora16)

**Optional**:
- Intersection Observer polyfill (for older browsers)

### Browser Testing Priority

1. **High Priority**: Chrome, Safari (most users)
2. **Medium Priority**: Firefox, Edge
3. **Low Priority**: Older browsers (graceful degradation)

## Future Enhancements

### Phase 2 Features (Post-MVP)

1. **Interactive Aura**
   - Click on Aura to show quick tips
   - Hover effects with micro-interactions
   - Voice/sound effects (optional)

2. **Contextual Messages**
   - Different tooltip messages based on section
   - Personalized greetings based on user state
   - Time-of-day greetings

3. **Advanced Animations**
   - Particle effects around Aura
   - More elaborate 3D rendering
   - Parallax effects

4. **Analytics**
   - Track user engagement with Aura
   - Measure scroll patterns
   - A/B test different animation styles

5. **Customization**
   - User preference to disable Aura
   - Different Aura themes/colors
   - Animation speed controls

## Conclusion

La animación de Aura transforma la landing page de Aurora16 de una experiencia estática a una experiencia guiada e interactiva. Aura actúa como un agente visual que acompaña al usuario, reforzando la propuesta de valor de Aurora16 como una plataforma donde la IA asiste al docente.

**Principios Clave**:
- Aura nunca desaparece, siempre acompaña
- Todas las transiciones son suaves y naturales
- El diseño respeta la accesibilidad y el rendimiento
- La implementación es modular y mantenible

**Próximos Pasos**:
1. Revisar y aprobar este documento de diseño
2. Crear el plan de implementación (tasks.md)
3. Comenzar desarrollo en fases
4. Iterar basándose en feedback y testing
