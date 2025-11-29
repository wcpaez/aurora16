# Plan de Implementación - Landing Page Aurora16

## Orden de Secciones
1. Header (sticky navigation)
2. Hero (esfera 3D + texto centrado)
3. Institutos con planes de estudio disponibles
4. Value Proposition
5. Cómo funciona (4 pasos)
6. Funcionalidades (4 features)
7. Testimonios (3 testimonios)
8. Planes (4 opciones de pricing)
9. CTA Final
10. Contacto
11. Footer

---

- [x] 1. Actualizar archivos de localización con contenido completo
  - Agregar traducciones en español para todas las secciones en `config/locales/es.yml`
  - Incluir: header, hero, institutos, value proposition, cómo funciona, features, testimonios, planes, contacto, CTA final, footer
  - Agregar traducciones en inglés en `config/locales/en.yml` como fallback
  - _Requirements: 1.1, 4.1, 4.2, 11.1, 12.1, 13.1, 14.1, 15.1, 16.1, 17.1, 18.1, 19.1, 20.1, 21.1_

- [x] 2. Crear componente Header con navegación institucional
  - [x] 2.1 Implementar header sticky con estilo institucional
    - Crear header con `sticky top-0 z-50` positioning
    - Aplicar fondo blanco/slate-50 con borde inferior slate-200
    - Usar contenedor max-w-7xl con padding responsive
    - _Requirements: 1.1, 1.2, 1.3, 1.5, 11.1_

  - [x] 2.2 Integrar logo actual de Aurora16
    - Mostrar logo existente "Aurora16 – Educación Superior con IA"
    - Alinear a la izquierda del header
    - Mantener diseño actual sin cambios
    - _Requirements: 1.1, 1.2, 11.1_

  - [x] 2.3 Crear barra de navegación con 8 enlaces a secciones
    - Agregar enlaces: Inicio, Por qué Aurora16, Cómo funciona, Funcionalidades, Testimonios, Planes, Institutos, Contacto
    - Implementar scroll suave a cada sección (anchor links con IDs)
    - Aplicar tipografía sans-serif con color slate-600
    - Agregar estados hover en slate-900
    - _Requirements: 1.1, 4.2, 9.1, 11.2, 11.3_

  - [x] 2.4 Implementar botón "Iniciar sesión" institucional
    - Agregar botón negro (variant: :primary) en extremo derecho
    - Usar helper button_classes del Design System
    - Sin uso de color púrpura
    - Enlazar a página de sign in
    - _Requirements: 1.2, 8.1, 11.4_

  - [x] 2.5 Hacer header responsive con menú hamburguesa
    - En mobile: colapsar navegación en icono hamburguesa
    - Mantener logo visible
    - Crear menú desplegable para navegación en mobile
    - Incluir botón "Iniciar sesión" dentro del menú desplegable
    - _Requirements: 9.1, 9.3, 9.4, 11.5_

- [x] 3. Construir sección Hero centrada con esfera 3D
  - [x] 3.1 Crear estructura de Hero centrada
    - Configurar fondo blanco con py-24 md:py-32 spacing
    - Layout centrado (text-center) con max-w-4xl mx-auto
    - Amplio espacio en blanco alrededor
    - _Requirements: 1.1, 1.3, 4.5, 12.1_

  - [x] 3.2 Implementar esfera 3D blanca con animación flotante
    - Crear elemento visual 3D blanco con sombras suaves (shadow-lg)
    - Aplicar animación mínima de flotación usando CSS transform y animation
    - Inspiración: Google Antigravity (movimiento sutil arriba/abajo)
    - Posicionar como elemento central visual (arriba o integrado con texto)
    - _Requirements: 1.4, 3.1, 3.4, 12.2_

  - [x] 3.3 Agregar contenido de texto centrado
    - Título principal serif (4xl/5xl): "Tú enseñas. La IA te asiste."
    - Subtítulo sans-serif (xl/2xl): "Una plataforma donde el conocimiento docente guía la inteligencia artificial."
    - Descripción sans-serif (lg): "Genera sílabos y sesiones de aprendizaje basadas en tu orientación en minutos."
    - Color slate-900 para título, slate-700 para subtítulo, slate-600 para descripción
    - Line-height generoso (leading-relaxed)
    - _Requirements: 1.1, 4.1, 4.2, 4.4, 12.3, 12.4_

  - [x] 3.4 Implementar dos CTAs centrados
    - Botón primario negro: "Iniciar sesión" (para usuarios existentes, enlaza a sign in)
    - Botón secundario: "Crea tu primer sílabo gratis" (para nuevos usuarios, enlaza a sign up)
    - Centrar ambos botones horizontalmente
    - Stack vertical en mobile, inline en desktop
    - Sin uso de color púrpura (no es componente IA)
    - _Requirements: 1.2, 8.1, 8.2, 12.5_

  - [x] 3.5 Aplicar animación fade-up al contenido
    - Animar entrada del contenido con fade-up suave
    - Esfera con animación flotante continua
    - Respetar prefers-reduced-motion
    - _Requirements: 3.1, 3.2, 3.4_

- [ ] 4. Crear sección "Institutos con planes de estudio disponibles"
  - [ ] 4.1 Construir estructura de sección de institutos
    - Fondo blanco o slate-50 con py-16 spacing
    - Título serif centrado: "Institutos con planes de estudio disponibles"
    - Subtítulo opcional: "Planes listos para ser usados por los docentes"
    - Usar max-w-7xl container
    - _Requirements: 1.1, 1.3, 4.1, 4.5, 13.1_

  - [ ] 4.2 Implementar grilla responsive de logos
    - Crear grid responsive: grid-cols-2 md:grid-cols-4 lg:grid-cols-6
    - Gap generoso: gap-8 md:gap-12
    - Centrar logos dentro de contenedores minimalistas
    - Mantener proporción de cada logo (object-fit: contain)
    - Aplicar escala de grises opcional para uniformidad estética
    - Amplio espacio en blanco entre logos
    - _Requirements: 1.3, 9.1, 9.3, 13.2, 13.3_

  - [ ] 4.3 Agregar animación fade-up a la grilla
    - Aplicar fade-up suave al cargar
    - Sin uso de color púrpura
    - _Requirements: 3.1, 3.4, 13.4_

- [ ] 5. Implementar sección Value Proposition institucional
  - [ ] 5.1 Crear estructura de Value Proposition
    - Fondo blanco con py-16 md:py-20 spacing
    - Layout centrado con max-w-4xl mx-auto
    - Amplio espacio en blanco
    - _Requirements: 1.1, 1.3, 4.5, 14.1_

  - [ ] 5.2 Agregar mensaje principal institucional
    - Título serif (2xl/3xl, centrado): "Aurora16 estandariza la planificación docente y fortalece la calidad educativa del instituto, facilitando los procesos institucionales como el licenciamiento."
    - Color slate-900, weight semibold
    - _Requirements: 1.1, 4.1, 4.3, 14.2_

  - [ ] 5.3 Presentar tres valores clave en estructura simple
    - Valor 1: "Estandarización académica" - Sílabos y sesiones con criterios uniformes
    - Valor 2: "El docente como protagonista" - IA organiza según criterio pedagógico
    - Valor 3: "Fortalecimiento institucional" - Calidad para licenciamiento
    - Layout: vertical stack o 3-column grid en desktop
    - Íconos minimalistas en slate (CheckCircle, User, Building, Award)
    - Tipografía sans-serif para descripciones
    - Sin uso de color morado
    - _Requirements: 1.2, 4.2, 4.5, 14.3, 14.4, 14.5_

- [ ] 6. Construir sección "Cómo Funciona" con 4 pasos
  - [ ] 6.1 Crear estructura de sección workflow
    - Fondo slate-50 o blanco con py-16
    - Título serif centrado (2xl/3xl): "Cómo funciona"
    - Layout vertical para pasos
    - _Requirements: 1.1, 1.3, 4.1, 4.5, 15.1_

  - [ ] 6.2 Implementar 4 pasos del proceso docente-centrado
    - Paso 1: "El docente selecciona lo esencial" (organización, plan, unidad)
      - Icon: MousePointerClick o CheckSquare (slate)
    - Paso 2: "Da las indicaciones desde su experiencia" (enfoque pedagógico)
      - Icon: MessageSquare o Edit (slate)
    - Paso 3: "La IA transforma esas indicaciones en estructura académica"
      - Icon: Zap (slate, NO púrpura)
    - Paso 4: "El docente valida, ajusta y genera sus sesiones"
      - Icon: CheckCircle o FileCheck (slate)
    - Cada paso con número grande y bold (slate-900)
    - Título sans-serif bold (slate-900)
    - Descripción sans-serif (slate-600, leading-relaxed)
    - Spacing generoso entre pasos
    - _Requirements: 4.1, 4.2, 4.3, 15.2, 15.3, 15.4, 15.5, 15.6_

  - [ ] 6.3 Aplicar animación fade-up a cada paso
    - Animación sutil al entrar en viewport
    - Sin uso de color púrpura (no es componente IA)
    - Tono humano reforzando rol del docente
    - _Requirements: 3.1, 3.4, 15.7_

- [ ] 7. Crear sección Features con 4 funcionalidades
  - [ ] 7.1 Construir estructura de Features
    - Fondo blanco con py-16 spacing
    - Título serif centrado: "Funcionalidades diseñadas para docentes"
    - Subtítulo sans-serif (slate-600): "Todo lo que necesitas para planificar con claridad y calidad."
    - Usar max-w-7xl container
    - _Requirements: 1.1, 1.3, 4.1, 4.5, 5.1, 16.1_

  - [ ] 7.2 Implementar grid de 4 tarjetas simétricas
    - Grid responsive: grid-cols-1 md:grid-cols-2 lg:grid-cols-4
    - Gap: gap-6
    - Tarjetas con border-slate-200, bg-white, shadow-sm, rounded-xl
    - Padding generoso (p-6)
    - _Requirements: 1.4, 1.5, 5.1, 9.1, 9.3, 16.2_

  - [ ] 7.3 Agregar 4 funcionalidades principales
    - Feature 1: "Estandarización institucional" (Icon: FileCheck/CheckSquare)
      - "Aurora16 genera sílabos y sesiones alineadas al formato y los criterios institucionales"
    - Feature 2: "Contenido estructurado basado en tu guía" (Icon: Edit/FileText)
      - "El docente aporta la experiencia y la IA organiza la información sin reemplazar su criterio"
    - Feature 3: "Continuidad entre sílabo y sesiones" (Icon: Link/ArrowRight)
      - "La plataforma evita el trabajo doble al generar sesiones coherentes a partir del sílabo validado"
    - Feature 4: "Ajustes rápidos y mejoras instantáneas" (Icon: Zap/RefreshCw)
      - "El docente puede modificar y regenerar partes específicas manteniendo su intención pedagógica"
    - Icon container: slate-200/60 background, slate-700 icon
    - Título serif (lg, semibold, slate-900)
    - Descripción sans-serif (sm, leading-relaxed, slate-600)
    - Sin uso de color púrpura
    - _Requirements: 4.1, 4.2, 5.2, 5.3, 5.4, 16.2_

  - [ ] 7.4 Aplicar animación fade-up a tarjetas
    - Animar entrada al viewport
    - _Requirements: 3.1, 3.4, 5.5, 16.3, 16.4_

- [ ] 8. Implementar sección Testimonios con 3 experiencias
  - [ ] 8.1 Crear estructura de Testimonios
    - Fondo blanco o slate-50 con py-16
    - Título serif centrado opcional: "Lo que dicen los docentes" o "Testimonios"
    - Grid responsive para tarjetas
    - _Requirements: 1.1, 1.3, 4.5, 17.1_

  - [ ] 8.2 Construir 3 tarjetas de testimonios
    - Tarjeta 1: Docente de Producción Agropecuaria
      - Quote: "Antes dedicarme a planificar me tomaba horas. Con Aurora16 siento que la plataforma me acompaña: yo pongo la intención pedagógica y la IA me ayuda a organizarlo. Ahora todo es más claro y puedo dedicar más tiempo a mis estudiantes."
    - Tarjeta 2: Docente de Diseño y Programación Web
      - Quote: "Lo que más valoro es que no pierdo mi estilo de enseñanza. Yo guío, la IA ordena y mejora la estructura. Mis sílabos tienen más calidad y claridad, sin que yo tenga que empezar desde cero."
    - Tarjeta 3: Docente del IESTP JCP
      - Quote: "Aurora16 me da tranquilidad. No solo ahorro tiempo, también siento que la plataforma entiende lo que quiero lograr como docente. Las sesiones salen alineadas, completas y con sentido pedagógico."
    - Border slate-200, bg-white, shadow-sm, rounded-xl, p-6
    - Quote: sans-serif, slate-700, leading-relaxed, italic opcional
    - Attribution: sans-serif, slate-600, sm size, bold
    - _Requirements: 1.4, 1.5, 4.2, 17.2, 17.3, 17.4_

  - [ ] 8.3 Hacer grid responsive de testimonios
    - Grid: grid-cols-1 md:grid-cols-3
    - Aplicar animación fade-up
    - Sin uso de color púrpura
    - _Requirements: 9.1, 9.3, 3.1, 3.4, 17.5_

- [ ] 9. Crear sección Planes con 4 opciones de pricing
  - [ ] 9.1 Construir estructura de Planes
    - Fondo blanco con py-16 spacing
    - Título serif centrado: "Planes"
    - Grid de 4 tarjetas
    - _Requirements: 1.1, 1.3, 4.1, 4.5, 18.1_

  - [ ] 9.2 Implementar 4 tarjetas de planes
    - Plan 1: "Free"
      - Price: "Gratis"
      - Features: 1 sílabo completo, hasta 16 sesiones
      - CTA: "Crea tu primer sílabo gratis" (black button)
    - Plan 2: "Plan Popular" (S/.39.90) - DESTACADO
      - Badge: "Más usado" (small pill at top, slate background)
      - Price: "S/.39.90" (large, bold)
      - Features: Hasta 4 unidades didácticas, sesiones asociadas
      - CTA: "Usar este plan" (black button)
      - Visual highlight: border-2 border-slate-300, shadow-md, optional bg-slate-50
    - Plan 3: "Plan Pro" (S/.49.90)
      - Price: "S/.49.90"
      - Features: Hasta 6 unidades, herramientas mejoradas
      - CTA: "Usar plan Pro" (black button)
    - Plan 4: "Plan Organizacional"
      - Price: "Contactar"
      - Features: Licenciamiento completo, estandarización, personalización, soporte
      - CTA: "Contactar para integración" (black button)
    - Card design: border-slate-200, bg-white, p-6 md:p-8, shadow-sm, rounded-xl
    - Title: serif, xl/2xl, semibold, slate-900
    - Price: sans-serif, 3xl/4xl, bold, slate-900
    - Features: sans-serif, sm, slate-600, list con checkmarks
    - Botones institucionales negros
    - Sin uso de color púrpura
    - _Requirements: 1.2, 1.4, 1.5, 4.1, 4.2, 8.1, 18.2, 18.3, 18.4, 18.5, 18.6_

  - [ ] 9.3 Hacer grid responsive de planes
    - Grid: grid-cols-1 md:grid-cols-2 lg:grid-cols-4
    - Aplicar fade-up animation
    - _Requirements: 9.1, 9.3_

- [ ] 10. Construir sección CTA Final motivadora
  - [ ] 10.1 Crear estructura de CTA Final
    - Fondo blanco con py-16 md:py-20 spacing
    - Layout centrado con max-w-3xl mx-auto
    - Amplio espacio en blanco
    - _Requirements: 1.1, 1.3, 4.5, 8.3, 20.1_

  - [ ] 10.2 Agregar contenido motivador
    - Título serif (2xl/3xl, centrado): "Planificar nunca fue tan claro."
    - Subtítulo sans-serif (lg, slate-600, centrado): "Comienza hoy con las herramientas que te ayudan a enseñar mejor."
    - Botón institucional negro centrado: "Crear tu primer sílabo gratis"
    - Ancho medio del botón
    - Enlazar a sign up page
    - _Requirements: 1.2, 4.1, 4.2, 8.1, 20.2, 20.3_

  - [ ] 10.3 Agregar objeto 3D blanco decorativo
    - Pequeño objeto 3D blanco con sombra suave
    - Animación mínima (subtle floating)
    - Coherencia visual con Hero sphere
    - No debe robar protagonismo al CTA
    - _Requirements: 1.4, 3.1, 20.4_

  - [ ] 10.4 Aplicar animación fade-up
    - Sin uso de color púrpura
    - _Requirements: 3.1, 3.4, 20.5_

- [ ] 11. Implementar sección Contacto simple y directa
  - [ ] 11.1 Crear estructura de Contacto
    - Fondo blanco o slate-50 con py-16 spacing
    - Layout de una columna, centrado
    - Título serif (2xl): "Contacto"
    - Breve línea: "Estamos aquí para ayudarte. Contáctanos por WhatsApp o correo."
    - _Requirements: 1.1, 1.3, 4.1, 4.5, 19.1, 19.2_

  - [ ] 11.2 Agregar botón WhatsApp institucional
    - Botón negro centrado con ícono WhatsApp
    - Texto: "Escribir por WhatsApp"
    - Enlace a número de WhatsApp (wa.me/51...)
    - _Requirements: 1.2, 8.1, 19.3_

  - [ ] 11.3 Mostrar correo institucional
    - Enlace discreto al correo (contacto@aurora16.com)
    - Ícono minimalista envelope en slate-400
    - Tipografía sans-serif, slate-600 con hover slate-900
    - Posicionado debajo del botón WhatsApp
    - _Requirements: 4.2, 19.4_

  - [ ] 11.4 Aplicar estilo limpio y profesional
    - Amplio espacio en blanco
    - Animación fade-up
    - Íconos lineales
    - Sin uso de color púrpura
    - Tono profesional y accesible
    - _Requirements: 1.3, 3.1, 3.4, 19.5_

- [ ] 12. Actualizar Footer con diseño institucional
  - [ ] 12.1 Crear estructura de Footer
    - Fondo blanco o slate-50
    - Borde superior slate-200 (border-t)
    - Padding generoso (py-12)
    - Layout multi-column grid en desktop, stacked en mobile
    - _Requirements: 1.1, 1.3, 1.5, 21.1_

  - [ ] 12.2 Agregar logo monocromo pequeño
    - Logo Aurora16 en versión monocroma
    - Alineado a la izquierda (o centrado en mobile)
    - _Requirements: 1.1, 1.2, 21.2_

  - [ ] 12.3 Crear estructura de enlaces en 3 columnas
    - Columna 1: Inicio, Planes, Contacto, Sobre Aurora16
    - Columna 2: Documentación, Ayuda, Iniciar sesión
    - Columna 3: Términos y condiciones, Política de privacidad
    - Enlaces slate-600 con hover slate-900
    - Tipografía sans-serif, sm size
    - Sin underline por defecto, underline en hover
    - _Requirements: 4.2, 21.3, 21.4_

  - [ ] 12.4 Agregar línea legal centrada
    - Texto: "© 2025 Aurora16. Todos los derechos reservados."
    - Centrado en la parte inferior
    - Color slate-600, sans-serif, xs/sm size
    - _Requirements: 4.2, 21.5_

  - [ ] 12.5 Asegurar diseño sobrio sin animaciones fuertes
    - Amplio espacio en blanco
    - Sin uso de color púrpura
    - Clean institutional feel
    - _Requirements: 1.3, 3.3, 21.6_

- [ ] 13. Implementar comportamiento responsive completo
  - [ ] 13.1 Verificar layouts mobile
    - Todas las secciones apilan en columna única
    - Tipografía ajustada para mobile (tamaños menores)
    - Botones touch-friendly (min-height 44px)
    - Navegación colapsada en hamburguesa
    - Hero: esfera y texto centrados verticalmente
    - Institutos: 2 columnas
    - Value Proposition: stack vertical
    - Cómo Funciona: pasos verticales
    - Features: 1 columna
    - Testimonios: 1 columna
    - Planes: 1 columna
    - _Requirements: 9.1, 9.2, 9.3, 9.4_

  - [ ] 13.2 Verificar layouts tablet
    - Transiciones de grid en breakpoint md (768px)
    - Ajustes de spacing y padding
    - Institutos: 4 columnas
    - Features: 2 columnas
    - Testimonios: 3 columnas (si cabe)
    - Planes: 2 columnas
    - _Requirements: 9.1, 9.3, 9.5_

  - [ ] 13.3 Verificar layouts desktop
    - Institutos: 6 columnas
    - Features: 4 columnas
    - Testimonios: 3 columnas
    - Planes: 4 columnas
    - Contenedores max-w-7xl centrados
    - Espaciado generoso entre secciones
    - _Requirements: 9.1, 9.3, 9.5_

- [ ] 14. Asegurar cumplimiento de accesibilidad
  - [ ] 14.1 Implementar estructura HTML semántica
    - Jerarquía de headings correcta (h1 en Hero, h2 en secciones, h3 en subsecciones)
    - Landmarks de sección apropiados (<header>, <nav>, <main>, <section>, <footer>)
    - Alt text descriptivo para esfera 3D, logos de institutos, íconos
    - _Requirements: 10.3, 10.4_

  - [ ] 14.2 Agregar estados de focus visibles
    - Focus rings en todos los elementos interactivos (botones, enlaces, menú)
    - Focus ring slate-900 para botones institucionales
    - Focus ring visible con suficiente contraste
    - _Requirements: 10.2_

  - [ ] 14.3 Verificar ratios de contraste
    - Slate-900 sobre blanco (botones primarios) - verificar WCAG AA
    - Slate-600 sobre blanco (texto de cuerpo) - verificar WCAG AA
    - Slate-700 sobre blanco (subtítulos) - verificar WCAG AA
    - Todos los textos deben cumplir estándares WCAG AA (4.5:1 mínimo)
    - _Requirements: 10.1_

  - [ ] 14.4 Soportar navegación por teclado
    - Orden de tab lógico (header → hero → secciones → footer)
    - Enter/Space activan botones y enlaces
    - Escape cierra menú hamburguesa
    - Todos los elementos interactivos accesibles por teclado
    - _Requirements: 10.5_

- [ ] 15. Optimización de rendimiento
  - [ ] 15.1 Optimizar imágenes
    - Convertir esfera 3D, logos e imágenes a WebP con fallback PNG/JPG
    - Agregar atributos width/height apropiados para evitar layout shift
    - Usar loading="lazy" para logos de institutos y elementos below-fold
    - Comprimir imágenes manteniendo calidad visual
    - _Requirements: 9.1, 9.5_

  - [ ] 15.2 Optimizar entrega de CSS
    - Asegurar que Tailwind purga clases no usadas en producción
    - Verificar CSS crítico inline para above-the-fold content
    - Probar métricas de carga: LCP < 2.5s, FCP < 1.5s, TTI < 3.5s
    - _Requirements: 9.1, 9.5_

- [ ] 16. Pruebas cross-browser
  - [ ] 16.1 Probar en navegadores principales
    - Verificar layout y funcionalidad en Chrome (latest)
    - Verificar layout y funcionalidad en Firefox (latest)
    - Verificar layout y funcionalidad en Safari (latest)
    - Verificar layout y funcionalidad en Edge (latest)
    - Verificar rendimiento de animaciones (60fps target)
    - Probar soporte de backdrop-blur con fallbacks si necesario
    - _Requirements: 9.1, 9.5_

  - [ ] 16.2 Probar preferencia de movimiento reducido
    - Verificar animaciones deshabilitadas con prefers-reduced-motion
    - Probar en configuración de navegador (Accessibility settings)
    - Asegurar funcionalidad completa sin animaciones
    - Esfera 3D debe detener animación flotante
    - _Requirements: 3.2, 3.4_
