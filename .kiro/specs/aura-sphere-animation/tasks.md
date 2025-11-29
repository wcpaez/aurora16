# Plan de Implementación - Animación de Aura

## Orden de Fases
1. Esfera estática (hero-docked)
2. Máquina de estados
3. Detección de scroll
4. Transiciones reversas
5. Animaciones
6. Pulido (tooltip, greeting, accesibilidad)
7. Testing y optimización

---

- [ ] 1. Crear componente de esfera estática de Aura
  - [ ] 1.1 Crear estructura HTML del componente esfera
    - Crear partial `app/views/components/aura/_sphere.html.erb`
    - Implementar estructura con divs anidados (sphere, inner, gradient, glow)
    - Agregar atributos data para Stimulus controller
    - Agregar atributos ARIA apropiados (role="img", aria-label)
    - _Requirements: 1.1, 1.2, 7.1, 7.2_

  - [ ] 1.2 Implementar estilos CSS base de la esfera
    - Crear archivo `app/assets/stylesheets/components/aura_sphere.css`
    - Definir variables CSS (colores, tamaños, transiciones)
    - Implementar estilos para .aura-sphere, .aura-sphere__inner
    - Crear gradiente radial púrpura/lila (#8627e5)
    - Implementar efecto de glow con filter y blur
    - _Requirements: 1.2, 7.1, 7.2, 7.3_

  - [ ] 1.3 Implementar estado hero-docked
    - Crear clase CSS .aura-sphere--hero-docked
    - Configurar tamaño large (var(--aura-size-large))
    - Posicionar centrado con margin auto
    - Agregar sombra enfatizada (drop-shadow con purple tint)
    - Implementar animación flotante muy sutil (aura-float-subtle)
    - _Requirements: 1.1, 1.2, 1.3, 1.4, 1.5_

  - [ ] 1.4 Integrar esfera en Hero de la landing page
    - Modificar `app/views/home/index.html.erb` (o vista correspondiente)
    - Agregar ID "hero-section" a la sección Hero
    - Renderizar componente Aura dentro del Hero
    - Verificar que esfera aparece centrada sobre el título
    - _Requirements: 1.1, 1.2_

  - [ ] 1.5 Agregar traducciones para Aura
    - Actualizar `config/locales/es.yml` con claves de Aura
    - Agregar: landing.aura.aria_label, tooltip, greeting (primary y secondary)
    - Actualizar `config/locales/en.yml` con traducciones en inglés
    - _Requirements: 1.1, 5.4, 5.5_

- [ ] 2. Implementar máquina de estados base
  - [ ] 2.1 Crear Stimulus controller para animación
    - Crear `app/javascript/controllers/aura_animation_controller.js`
    - Definir state value (hero-docked, guide-floating, cta-docked, footer-docked)
    - Implementar método connect() con inicialización
    - Implementar método disconnect() con limpieza
    - _Requirements: 1.1, 2.1, 3.1, 4.1, 5.1, 6.1_

  - [ ] 2.2 Implementar gestión de estado
    - Crear objeto de estado interno (current, previous, isTransitioning)
    - Implementar método transitionTo(newState) con lock de transición
    - Implementar métodos para cada estado (setHeroDocked, setGuideFloating, etc.)
    - Agregar logging para debugging de transiciones
    - _Requirements: 1.5, 2.7, 3.1, 4.1, 5.1, 6.1_

  - [ ] 2.3 Crear estilos CSS para todos los estados
    - Implementar .aura-sphere--guide-floating (fixed, left: 2rem, top: 25vh, medium size)
    - Implementar .aura-sphere--cta-docked (relative, small size, no animation)
    - Implementar .aura-sphere--footer-docked (relative, small size, no animation)
    - Configurar transiciones CSS entre estados
    - _Requirements: 3.1, 3.2, 3.3, 4.1, 4.5, 5.1, 5.3_

  - [ ] 2.4 Implementar cambios de estado manuales (para testing)
    - Agregar métodos públicos para forzar cambios de estado
    - Permitir testing manual desde consola del navegador
    - Verificar que clases CSS se aplican correctamente
    - _Requirements: 1.5, 2.7, 3.1, 4.1, 5.1, 6.1_

- [ ] 3. Implementar detección de scroll y transiciones forward
  - [ ] 3.1 Crear utilidad Scroll Observer
    - Crear `app/javascript/utilities/aura_scroll_observer.js`
    - Implementar clase AuraScrollObserver con Intersection Observer API
    - Configurar observers para Hero, CTA Final y Footer
    - Definir thresholds apropiados ([0, 0.3, 0.4, 0.5, 0.6, 0.7, 1.0])
    - _Requirements: 2.1, 3.1, 4.1, 5.1, 6.1_

  - [ ] 3.2 Agregar IDs a secciones de la landing
    - Agregar id="hero-section" a sección Hero
    - Agregar id="cta-final-section" a sección CTA Final
    - Agregar id="footer-section" a sección Footer
    - Verificar que IDs son únicos y accesibles
    - _Requirements: 2.1, 3.1, 4.1, 5.1, 6.1_

  - [ ] 3.3 Conectar scroll observer con controller
    - Inicializar AuraScrollObserver en connect()
    - Implementar callbacks para cambios de visibilidad
    - Implementar lógica: Hero < 40% → transición a guide-floating
    - Implementar lógica: CTA Final 50% → transición a cta-docked
    - Implementar lógica: Footer 30% → transición a footer-docked
    - _Requirements: 2.1, 2.2, 2.3, 2.4, 3.1, 4.1, 5.1, 6.1_

  - [ ] 3.4 Implementar fallback para navegadores sin Intersection Observer
    - Detectar soporte de Intersection Observer
    - Implementar listener de scroll throttled como fallback
    - Calcular visibilidad de secciones manualmente
    - _Requirements: 2.1, 3.1, 4.1, 5.1, 6.1_

- [ ] 4. Implementar transiciones reversas (scroll hacia arriba)
  - [ ] 4.1 Implementar detección de dirección de scroll
    - Trackear posición de scroll anterior
    - Determinar si usuario scrollea hacia arriba o abajo
    - Ajustar lógica de transiciones según dirección
    - _Requirements: 6.1, 6.2, 6.3, 6.4, 6.5_

  - [ ] 4.2 Implementar transiciones reversas
    - footer-docked → cta-docked cuando Footer no visible
    - cta-docked → guide-floating cuando CTA Final no visible
    - guide-floating → hero-docked cuando Hero > 60% visible
    - Usar mismas animaciones pero en reversa
    - _Requirements: 6.1, 6.2, 6.3, 6.4, 6.5, 6.6, 6.7_

  - [ ] 4.3 Asegurar continuidad visual
    - Verificar que Aura nunca desaparece durante transiciones
    - Implementar interpolación continua de posición
    - Prevenir saltos o glitches visuales
    - _Requirements: 6.6, 6.7_

- [ ] 5. Implementar animaciones detalladas
  - [ ] 5.1 Crear animación de undocking (hero → guide)
    - Implementar keyframe aura-undock-release
    - Step 1 (0-250ms): translateY(-12px), scale(1.05 → 1.0)
    - Step 2 (250-700ms): cambio a fixed, movimiento a left: 2rem, scale a 0.6-0.7
    - Usar easing cubic-bezier(0.22, 1, 0.36, 1)
    - Suavizar transición de sombra (emphasized → soft)
    - _Requirements: 2.1, 2.2, 2.3, 2.4, 2.5, 2.7_

  - [ ] 5.2 Implementar animación flotante para guide-floating
    - Crear keyframe aura-float-guide
    - Ciclo de 4-6 segundos
    - Desplazamiento vertical de 4-6px
    - Easing suave (ease-in-out)
    - _Requirements: 3.1, 3.4_

  - [ ] 5.3 Implementar micro-bounce para docking en CTA
    - Crear keyframe aura-dock-bounce
    - Duración 150ms
    - Scale: 1.0 → 1.05 → 1.0
    - Aplicar al llegar a cta-docked
    - _Requirements: 4.1, 4.4_

  - [ ] 5.4 Implementar animación de glow pulse
    - Crear keyframe aura-glow-pulse
    - Ciclo de 4 segundos
    - Opacity: 0.6 → 0.8 → 0.6
    - Aplicar a .aura-sphere__glow
    - _Requirements: 1.2, 7.1_

  - [ ] 5.5 Optimizar animaciones para performance
    - Usar transform en lugar de left/top
    - Agregar will-change: transform, opacity
    - Implementar contain: layout style paint
    - Verificar 60fps en DevTools
    - _Requirements: 2.5, 3.4, 4.4, 5.3_


- [ ] 6. Implementar pulido y características adicionales
  - [ ] 6.1 Crear componente tooltip
    - Crear partial `app/views/components/aura/_tooltip.html.erb`
    - Crear estilos en `app/assets/stylesheets/components/aura_tooltip.css`
    - Posicionar tooltip a la derecha de Aura (left: calc(100% + 1rem))
    - Implementar fade-in/fade-out con transiciones CSS
    - _Requirements: 2.6_

  - [ ] 6.2 Integrar tooltip en animación de undocking
    - Agregar target de Stimulus para tooltip
    - Mostrar tooltip a los 500ms del undocking
    - Ocultar tooltip a los 2500ms
    - Texto: "Te acompaño en el recorrido"
    - _Requirements: 2.6_

  - [ ] 6.3 Crear componente greeting para footer
    - Crear partial `app/views/components/aura/_greeting.html.erb`
    - Crear estilos en `app/assets/stylesheets/components/aura_greeting.css`
    - Implementar dos líneas de texto (primary y secondary)
    - Implementar fade-in con translateY
    - _Requirements: 5.4, 5.5_

  - [ ] 6.4 Integrar greeting en footer
    - Agregar slot para Aura en footer (id="aura-footer-slot")
    - Renderizar componente greeting dentro del slot
    - Mostrar greeting 200ms después de que Aura llegue al footer
    - Texto: "Hola, soy Aura." / "Estoy aquí para ayudarte a planificar mejor tus cursos."
    - _Requirements: 5.1, 5.2, 5.3, 5.4, 5.5_

  - [ ] 6.5 Crear slots para Aura en CTA Final
    - Agregar div con id="aura-cta-slot" en sección CTA Final
    - Posicionar slot apropiadamente en el diseño
    - Verificar que Aura se posiciona correctamente al acoplar
    - _Requirements: 4.1, 4.2, 4.6_

  - [ ] 6.6 Implementar soporte para reduced motion
    - Detectar prefers-reduced-motion en controller
    - Deshabilitar animaciones flotantes si está activo
    - Usar transiciones simples (opacity, transform) en lugar de animaciones complejas
    - Mantener toda la funcionalidad
    - _Requirements: 3.6, 9.1, 9.2, 9.3, 9.4_

  - [ ] 6.7 Implementar ajustes responsive para mobile
    - Reducir tamaños de Aura en mobile (70-80% de desktop)
    - Ajustar posición de guide-floating (left: 1rem, top: 20vh)
    - Considerar deshabilitar guide-floating en pantallas muy pequeñas (< 480px)
    - Verificar que Aura no tapa contenido en mobile
    - _Requirements: 3.7, 8.2, 8.3, 10.1, 10.2, 10.3, 10.4_

  - [ ] 6.8 Ajustar layout de contenido para Aura
    - Modificar contenedor de contenido principal (.landing-content)
    - Agregar margen izquierdo en desktop para evitar overlap con guide-floating
    - Usar max-width y margin auto para centrar contenido
    - Verificar que ningún texto o botón queda tapado
    - _Requirements: 3.5, 8.1, 8.4_

- [ ] 7. Testing y optimización
  - [ ] 7.1 Escribir unit tests para controller
    - Crear `test/javascript/controllers/aura_animation_controller.test.js`
    - Test: Inicialización en estado hero-docked
    - Test: Transiciones forward (hero → guide → cta → footer)
    - Test: Transiciones reverse (footer → cta → guide → hero)
    - Test: Lock de transición previene overlaps
    - Test: Reduced motion deshabilita animaciones
    - _Requirements: 1.1, 2.1, 3.1, 4.1, 5.1, 6.1, 9.1_

  - [ ] 7.2 Escribir integration tests
    - Crear `test/system/aura_animation_test.rb`
    - Test: Full scroll journey (top to bottom)
    - Test: Reverse scroll journey (bottom to top)
    - Test: Aura nunca desaparece durante transiciones
    - Test: Contenido no queda tapado por Aura
    - _Requirements: 1.1, 2.1, 3.1, 4.1, 5.1, 6.1, 8.1_

  - [ ] 7.3 Realizar testing manual cross-browser
    - Verificar en Chrome (latest)
    - Verificar en Firefox (latest)
    - Verificar en Safari (latest)
    - Verificar en Edge (latest)
    - Documentar cualquier issue específico de navegador
    - _Requirements: 1.1, 2.1, 3.1, 4.1, 5.1, 6.1_

  - [ ] 7.4 Realizar testing de performance
    - Medir frame rate con DevTools (target: 60fps)
    - Verificar que transiciones completan en tiempo especificado
    - Medir uso de memoria (target: < 10MB)
    - Optimizar si es necesario
    - _Requirements: 2.5, 3.4, 4.4, 5.3_

  - [ ] 7.5 Realizar auditoría de accesibilidad
    - Verificar atributos ARIA correctos
    - Verificar que Aura no interfiere con navegación por teclado
    - Verificar soporte de reduced motion
    - Verificar que elementos interactivos permanecen accesibles
    - Usar herramientas como axe DevTools
    - _Requirements: 9.1, 9.2, 9.3, 9.4, 10.5_

  - [ ] 7.6 Implementar manejo de errores
    - Verificar que secciones requeridas existen (hero, cta-final, footer)
    - Implementar fallback si Intersection Observer no soportado
    - Agregar logging de errores para debugging
    - Deshabilitar animación si hay problemas críticos
    - _Requirements: 1.1, 2.1, 3.1, 4.1, 5.1, 6.1_

  - [ ] 7.7 Optimizar assets para producción
    - Verificar que CSS se compila y minifica correctamente
    - Verificar que JS se compila y minifica correctamente
    - Configurar cache busting con asset fingerprinting
    - Verificar que assets se cargan desde CDN si aplica
    - _Requirements: 1.1, 2.1, 3.1, 4.1, 5.1, 6.1_

  - [ ] 7.8 Implementar feature flag (opcional)
    - Crear variable de entorno AURA_ANIMATION_ENABLED
    - Agregar condicional en vista para renderizar Aura
    - Permitir habilitar/deshabilitar fácilmente en producción
    - _Requirements: 1.1_

- [ ] 8. Checkpoint final - Verificación completa
  - Verificar que todos los tests pasan
  - Verificar que la animación funciona en todos los navegadores
  - Verificar que la experiencia mobile es apropiada
  - Verificar que la accesibilidad cumple estándares
  - Verificar que el performance es óptimo (60fps)
  - Solicitar feedback del usuario si surgen dudas

