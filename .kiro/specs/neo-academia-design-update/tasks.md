# Implementation Plan

- [x] 1. Actualizar Design Tokens con paleta Neo-Academia Institucional
  - Modificar `config/design_tokens.rb` para cambiar el color primario de morado a negro/graphite (slate-900)
  - Crear nueva categoría de color `ai` con el morado #8627e5 y su escala completa
  - Actualizar la paleta neutral para usar la escala slate en lugar de grayscale genérico
  - Definir nuevas sombras suaves apropiadas para el estilo Flat 2.0
  - Agregar tokens específicos para efectos de IA (ai_glow, ai_glow_strong, ai_blur)
  - Actualizar la configuración de tipografía para incluir Merriweather como font-serif
  - _Requirements: 2.1, 2.2, 2.3, 2.4, 2.5_

- [x] 2. Actualizar configuración de Tailwind CSS
  - Modificar `app/assets/tailwind/application.css` para aplicar los nuevos design tokens como variables CSS
  - Configurar `@theme` con las nuevas escalas de colores (primary como slate, ai como purple)
  - Definir variables de tipografía serif (Merriweather) y sans (Inter)
  - Crear keyframe `fade-up` para animaciones suaves sin bounces
  - Implementar clase utility `.animate-fade-up` con timing cubic-bezier(0.22, 1, 0.36, 1)
  - Crear clase utility `.ai-glow-spot` para el efecto de glow controlado en componentes IA
  - Agregar soporte para `prefers-reduced-motion` que deshabilite animaciones
  - _Requirements: 3.1, 3.2, 3.3, 3.4, 3.5_

- [ ] 3. Actualizar helper methods del sistema de diseño
  - Modificar `button_classes` en `app/helpers/design_system_helper.rb` para que `variant: :primary` genere clases con bg-slate-900
  - Crear nueva variante `variant: :ai` que genere clases con bg-[#8627e5] y shadow específica
  - Actualizar variante `variant: :secondary` para usar slate-600 en lugar de cyan
  - Crear método `ai_insight_panel_classes` que retorne clases para el panel de insights IA
  - Crear método `ai_badge_classes` que retorne clases para badges de IA en morado claro
  - Crear método `ai_glow_spot_classes` que retorne clases para el spot de glow de fondo
  - Actualizar `card_classes` para usar bordes finos (border-slate-200) y sombras suaves
  - Crear método `heading_classes` que acepte parámetro `serif` para alternar entre font-serif y font-sans
  - _Requirements: 4.1, 4.2, 4.3, 4.4, 4.5_

- [ ] 4. Crear componentes visuales para elementos de IA
  - Crear partial `app/views/components/ai/_insight_panel.html.erb` para panel de insights con glow controlado
  - Implementar estructura del insight panel con título, lista de sugerencias y botón morado
  - Agregar glow spot de fondo usando `ai_glow_spot_classes` (máximo 1 por vista)
  - Crear partial `app/views/components/ai/_badge.html.erb` para badges de IA en morado claro
  - Implementar badge con icono opcional y texto
  - Crear partial `app/views/components/_pill.html.erb` para etiquetas institucionales sobrias
  - Asegurar que todos los componentes usen animación fade-up
  - _Requirements: 5.1, 5.2, 5.3, 5.4, 5.5_

- [x] 5. Actualizar steering documentation del sistema de diseño
  - Modificar `.kiro/steering/design-system.md` para reflejar la nueva filosofía Neo-Academia Institucional
  - Actualizar sección "Design Philosophy" con el nuevo enfoque: base sobria institucional + acento IA
  - Reescribir sección "Color Palette" especificando negro/graphite como primario y morado solo para IA
  - Actualizar sección "Typography" documentando serif para títulos y sans para UI
  - Agregar sección "Visual Identity Rules" con reglas claras (no morado global, no neon, no saturación de animaciones)
  - Documentar nuevos patrones: Hero Editorial, AI Insight Panel, AI Badges
  - Actualizar sección "Components" con ejemplos de botones primarios negros y botones AI morados
  - Agregar sección "AI Components" documentando insight panels, badges y uso de glow
  - Actualizar "Best Practices" con guías de uso del morado exclusivamente para IA
  - Incluir ejemplos de código actualizados con las nuevas variantes
  - _Requirements: 1.1, 1.2, 1.3, 1.4, 1.5, 6.1, 6.2, 6.3, 6.4, 6.5, 7.1, 7.2, 7.3, 7.4, 7.5_

- [ ] 6. Actualizar documentación visual del sistema de diseño
  - Modificar `app/views/design_system/buttons.html.erb` para mostrar ejemplos de botones primarios negros
  - Agregar ejemplos de botones AI morados con shadow característica
  - Actualizar `app/views/design_system/typography.html.erb` para mostrar títulos serif y UI sans
  - Crear o actualizar vista para mostrar componentes AI (insight panels, badges)
  - Agregar ejemplos de spacing amplio y sombras suaves Flat 2.0
  - Incluir ejemplos de animaciones fade-up
  - Mostrar patrones completos: Hero Editorial con mensaje institucional + panel IA
  - Documentar visualmente la regla de máximo 1 glow spot por vista
  - _Requirements: 8.1, 8.2, 8.3, 8.4, 8.5_

- [ ] 7. Testing y validación visual
  - Verificar que botones primarios usen bg-slate-900 en toda la aplicación
  - Verificar que elementos AI usen bg-[#8627e5] exclusivamente
  - Validar que títulos usen font-serif (Merriweather)
  - Validar que UI use font-sans (Inter)
  - Verificar que sombras sean suaves (Flat 2.0)
  - Validar que animaciones sean fade-up sin bounces
  - Verificar que glow spots estén limitados a máximo 1 por vista
  - Validar contraste de colores para cumplimiento WCAG AA
  - Verificar que prefers-reduced-motion deshabilite animaciones
  - _Requirements: Todos_
