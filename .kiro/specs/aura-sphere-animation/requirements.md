# Requirements Document

## Introduction

Implementación de la animación interactiva de la esfera "Aura" en la landing page de Aurora16. Aura es el agente visual de inteligencia artificial que guía al docente a través de la plataforma. La esfera lila representa a Aura y debe comportarse como si estuviera "acoplada" a diferentes secciones de la página, acompañando al usuario durante su recorrido por la landing. La animación incluye múltiples estados (acoplada al Hero, flotando como guía lateral, acoplada al CTA final, y finalmente en el footer) con transiciones suaves entre ellos basadas en el scroll del usuario. Aura nunca desaparece ni salta entre estados, siempre acompaña al usuario de manera fluida y coherente.

## Glossary

- **Aura**: Agente visual de inteligencia artificial que guía al docente dentro de Aurora16, representado por la esfera lila
- **Aurora16**: Plataforma académica completa para planificación docente
- **Esfera Lila**: Elemento visual 3D con degradado morado/lila (#8627e5) que representa a Aura
- **Estado de Acoplamiento (Docked)**: Estado en el que la esfera está fija en una posición específica de una sección
- **Estado de Guía (Guide-Floating)**: Estado en el que la esfera flota en posición fija lateral acompañando al usuario
- **Hero-Docked**: Estado inicial donde la esfera está acoplada al Hero
- **Guide-Floating**: Estado donde la esfera flota en el lado izquierdo del viewport
- **CTA-Docked**: Estado donde la esfera está acoplada a la sección CTA Final
- **Footer-Docked**: Estado final donde la esfera está acoplada debajo del logo en el footer
- **Desacople (Undocking)**: Animación de transición cuando la esfera se suelta de una sección
- **Tooltip**: Mensaje pequeño que aparece cerca de la esfera ("Te acompaño en el recorrido")
- **Prefers-Reduced-Motion**: Preferencia del usuario para reducir animaciones

## Requirements

### Requirement 1

**User Story:** Como visitante de la landing page, quiero ver a Aura (la esfera lila) acoplada al Hero inicialmente, para que entienda que este agente visual me acompañará en mi recorrido por Aurora16.

#### Acceptance Criteria

1. WHEN the Landing Page loads, THE System SHALL display Aura (the purple sphere) centered above the Hero title
2. THE System SHALL apply the purple/lilac design with gradient, glow, and appropriate size to Aura
3. THE System SHALL make Aura appear "docked" or "resting" on the Hero with a slightly emphasized shadow or soft halo beneath it
4. THE System SHALL apply a very subtle pulse or floating animation (almost imperceptible) to give Aura a sense of being alive but at rest
5. THE System SHALL maintain this "hero-docked" state until the user begins scrolling

### Requirement 2

**User Story:** Como visitante que comienza a hacer scroll, quiero ver a Aura desacoplarse del Hero y moverse al lado de la página, para que sienta que este agente me acompaña en mi recorrido.

#### Acceptance Criteria

1. WHEN the user scrolls down and the Hero section is no longer occupying most of the screen, THE System SHALL initiate Aura's undocking animation
2. THE System SHALL execute the undocking animation in 2 steps with total duration of 600-800ms
3. WHEN executing step 1 (0-250ms), THE System SHALL move Aura slightly upward (translateY -10px to -12px), soften the shadow beneath, and briefly scale to 1.05 before returning to 1.0
4. WHEN executing step 2 (250-700ms), THE System SHALL change Aura to position fixed, move it from center to left side of viewport (left: 2rem, top: 25vh), and reduce its size to medium scale (0.6-0.7 of Hero size)
5. THE System SHALL use smooth easing curve cubic-bezier(0.22, 1, 0.36, 1) for the transition
6. THE System SHALL optionally display a small tooltip near Aura with text "Te acompaño en el recorrido" that fades in and out
7. THE System SHALL transition Aura to "guide-floating" state after completing the animation

### Requirement 3

**User Story:** Como visitante navegando por el contenido principal, quiero que Aura permanezca visible en el lado izquierdo, para que sienta la presencia constante de este agente guía.

#### Acceptance Criteria

1. WHILE the user navigates through main content sections (Value, Cómo funciona, Features, Testimonios, Planes), THE System SHALL maintain Aura in "guide-floating" state
2. THE System SHALL position Aura with position fixed at left: 2rem and top: 25vh on desktop
3. THE System SHALL keep Aura at medium size (smaller than Hero, not distracting)
4. THE System SHALL apply a very smooth vertical floating animation with 4-6 second cycle and 4-6px up/down displacement with smooth easing
5. THE System SHALL ensure main content text is within a centered container (max-width + margin: 0 auto) so Aura never overlaps text
6. WHEN the user has prefers-reduced-motion enabled, THE System SHALL disable the floating animation
7. WHEN viewed on small screens (< 640px), THE System SHALL reduce Aura's size further and position it closer to the edge, or optionally disable guide mode on mobile

### Requirement 4

**User Story:** Como visitante que llega a la sección CTA Final, quiero ver a Aura acoplarse a esa sección, para que entienda que hemos llegado a un punto de acción importante.

#### Acceptance Criteria

1. WHEN the CTA Final section enters the viewport (approximately 50% visible), THE System SHALL transition Aura from "guide-floating" to "cta-docked" state
2. THE System SHALL animate Aura from its fixed left position to the sphere slot within the CTA Final section
3. THE System SHALL change Aura's size to small, consistent with the CTA Final section design
4. THE System SHALL apply a very soft micro-bounce effect when "docking" (small scale 1.05 → 1.0 in 150ms)
5. THE System SHALL stop the floating animation and keep Aura fixed in this state
6. THE System SHALL change Aura's position to relative within the CTA Final container

### Requirement 5

**User Story:** Como visitante que continúa scrolleando hacia el footer, quiero ver a Aura moverse al footer con un mensaje de saludo, para que sienta una conclusión natural del recorrido con este agente guía.

#### Acceptance Criteria

1. WHEN the user continues scrolling and the footer enters viewport (30-40% visible), THE System SHALL move Aura from CTA Final to a slot below the Aurora16 logo in the footer
2. THE System SHALL apply a smooth animation similar to previous transitions (300-500ms duration)
3. THE System SHALL maintain Aura at small size in the footer position
4. WHEN Aura's movement completes, THE System SHALL display a short text next to Aura with fade-in: "Hola, soy Aura."
5. THE System SHALL optionally display a second line: "Estoy aquí para ayudarte a planificar mejor tus cursos."
6. THE System SHALL keep Aura completely still in the footer (no floating animation) as final resting state
7. THE System SHALL maintain this "footer-docked" state as the final state

### Requirement 6

**User Story:** Como visitante que hace scroll hacia arriba, quiero que Aura me acompañe regresando por las mismas posiciones, para que sienta que este agente nunca me abandona y la experiencia sea coherente en ambas direcciones.

#### Acceptance Criteria

1. WHEN the user scrolls up and the footer is no longer visible, THE System SHALL transition Aura from "footer-docked" back to "cta-docked" with smooth animation
2. WHEN the user scrolls up and the CTA Final is no longer visible, THE System SHALL transition Aura from "cta-docked" back to "guide-floating" with smooth animation
3. WHEN the user scrolls up and the Hero becomes mostly visible again (60-70%), THE System SHALL transition Aura from "guide-floating" back to "hero-docked" with smooth animation
4. THE System SHALL respect the same smooth animations for position and scale changes when transitioning backwards
5. THE System SHALL ensure all state transitions are smooth and consistent regardless of scroll direction
6. THE System SHALL ensure Aura never disappears or jumps between states during scroll transitions
7. THE System SHALL maintain Aura's continuous presence throughout all scroll interactions

### Requirement 7

**User Story:** Como visitante, quiero que el color y diseño de Aura permanezcan consistentes, para que la identidad visual de este agente se mantenga clara.

#### Acceptance Criteria

1. THE System SHALL maintain the purple/lilac gradient, glow, and current style of Aura across all states
2. THE System SHALL NOT change Aura's color in any state
3. THE System SHALL only improve render quality, shadows, or similar enhancements without changing the color
4. THE System SHALL preserve Aura's visual identity as the AI guide agent throughout all animations

### Requirement 8

**User Story:** Como visitante, quiero que Aura nunca tape contenido importante, para que pueda leer y navegar sin obstrucciones.

#### Acceptance Criteria

1. WHEN in guide-floating mode, THE System SHALL ensure Aura's fixed lateral position and the text container's max-width prevent any paragraph or button from being covered
2. THE System SHALL adjust Aura's size and position on mobile if necessary to avoid covering content
3. THE System SHALL optionally disable guide mode on mobile if it interferes with content readability
4. THE System SHALL ensure all interactive elements remain accessible and visible at all times

### Requirement 9

**User Story:** Como visitante con preferencias de accesibilidad, quiero que las animaciones respeten mi configuración de movimiento reducido, para que la experiencia sea cómoda.

#### Acceptance Criteria

1. WHEN the user has prefers-reduced-motion: reduce enabled, THE System SHALL avoid large animations and use only very smooth transitions
2. THE System SHALL use direct position changes with subtle fade transitions instead of elaborate movements when reduced motion is preferred
3. THE System SHALL disable the floating animation in guide-floating state when reduced motion is preferred
4. THE System SHALL maintain all functionality while respecting accessibility preferences

### Requirement 10

**User Story:** Como visitante en dispositivos móviles, quiero que la animación de la esfera se adapte al tamaño de pantalla, para que la experiencia sea apropiada en mi dispositivo.

#### Acceptance Criteria

1. WHEN viewed on small screens (< 640px), THE System SHALL reduce the sphere size further in guide-floating mode
2. THE System SHALL position the sphere closer to the edge on mobile devices
3. THE System SHALL optionally disable guide-floating mode on mobile if it interferes with content
4. THE System SHALL ensure all sphere states work correctly on mobile, tablet, and desktop viewports
5. THE System SHALL maintain smooth animations appropriate for each device size
