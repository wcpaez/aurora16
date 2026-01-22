# Guía de SEO - Aurora16

## Meta Tags Implementados

### Tags Predeterminados (Home Page)

**Title**: Aurora16 - Genera sílabos y planes semanales con IA en minutos

**Description**: Genera sílabos completos y cronogramas semanales automáticamente con IA. De 8 horas a 5 minutos. 16 semanas de contenido alineado al plan curricular. Para docentes de institutos técnicos.

**Keywords**: sílabo, plan de estudios, generación automática, IA educativa, institutos técnicos, planificación académica, cronograma semanal, competencias curriculares

### Open Graph Tags (Facebook, LinkedIn)
- `og:type`: website
- `og:url`: URL actual de la página
- `og:title`: Título personalizable
- `og:description`: Descripción personalizable
- `og:image`: Imagen para compartir en redes sociales

### Twitter Card Tags
- `twitter:card`: summary_large_image
- `twitter:url`: URL actual de la página
- `twitter:title`: Título personalizable
- `twitter:description`: Descripción personalizable
- `twitter:image`: Imagen para compartir

### Structured Data (JSON-LD)
- **SoftwareApplication**: Información de la aplicación
- **Organization**: Información de la organización

## Cómo Personalizar SEO en Otras Páginas

### Método 1: Usando el Helper `set_meta_tags`

En cualquier vista, puedes usar el helper para establecer meta tags personalizados:

```erb
<% set_meta_tags(
  title: "Mis Cursos",
  description: "Gestiona todos tus cursos y sílabos en un solo lugar",
  keywords: "cursos, gestión académica, sílabos",
  og_image: image_url('cursos-og.png')
) %>
```

### Método 2: Usando `content_for` Directamente

```erb
<% content_for :title, "Mis Cursos" %>
<% content_for :description, "Gestiona todos tus cursos y sílabos en un solo lugar" %>
<% content_for :og_image, image_url('cursos-og.png') %>
```

### Método 3: Structured Data Personalizado

Para agregar datos estructurados específicos de página:

```erb
<% content_for :structured_data do %>
  <script type="application/ld+json">
  {
    "@context": "https://schema.org",
    "@type": "Course",
    "name": "<%= @course.name %>",
    "description": "<%= @course.description %>",
    "provider": {
      "@type": "Organization",
      "name": "Aurora16"
    }
  }
  </script>
<% end %>
```

## Imágenes para Redes Sociales

### Tamaños Recomendados

- **Open Graph (Facebook, LinkedIn)**: 1200x630px
- **Twitter Card**: 1200x675px (16:9) o 1200x1200px (1:1)

### Ubicación

Coloca las imágenes en `app/assets/images/` y referéncialas con:

```erb
<% set_meta_tags(og_image: image_url('mi-imagen-og.png')) %>
```

### Imagen Predeterminada

Actualmente se usa `og-image.png` como imagen predeterminada. Asegúrate de crear esta imagen con:
- Dimensiones: 1200x630px
- Contenido: Logo de Aurora16 + tagline
- Formato: PNG o JPG

## Ejemplos por Tipo de Página

### Página de Curso Individual

```erb
<% set_meta_tags(
  title: @course.name,
  description: "Sílabo y cronograma completo para #{@course.name}. Generado automáticamente con IA.",
  keywords: "#{@course.name}, sílabo, cronograma, #{@organization.name}"
) %>
```

### Página de Perfil de Programa

```erb
<% set_meta_tags(
  title: "#{@program.name} - #{@organization.name}",
  description: "Plan de estudios completo de #{@program.name}. #{@program.duration_years} años, #{@program.total_credits} créditos.",
  keywords: "#{@program.name}, plan de estudios, #{@organization.name}, carrera técnica"
) %>
```

### Página de Dashboard

```erb
<% set_meta_tags(
  title: "Mi Dashboard",
  description: "Gestiona tus cursos, sílabos y cronogramas en Aurora16"
) %>
```

## Verificación de SEO

### Herramientas Recomendadas

1. **Google Search Console**: https://search.google.com/search-console
2. **Facebook Sharing Debugger**: https://developers.facebook.com/tools/debug/
3. **Twitter Card Validator**: https://cards-dev.twitter.com/validator
4. **LinkedIn Post Inspector**: https://www.linkedin.com/post-inspector/

### Checklist de Verificación

- [ ] Title único y descriptivo (50-60 caracteres)
- [ ] Description clara y atractiva (150-160 caracteres)
- [ ] Keywords relevantes (5-10 palabras clave)
- [ ] Imagen OG creada (1200x630px)
- [ ] Structured data válido (verificar con Google Rich Results Test)
- [ ] URLs canónicas correctas
- [ ] Sin contenido duplicado

## Mejores Prácticas

1. **Títulos**: Incluye palabras clave principales al inicio
2. **Descripciones**: Usa llamados a la acción claros
3. **Keywords**: No abuses, 5-10 palabras clave relevantes
4. **Imágenes**: Usa imágenes de alta calidad con texto legible
5. **Structured Data**: Mantén actualizado con cambios en el contenido
6. **URLs**: Usa URLs limpias y descriptivas
7. **Mobile**: Asegúrate que todo se vea bien en móvil

## Monitoreo

### Métricas Clave

- Click-through rate (CTR) en resultados de búsqueda
- Impresiones en Google Search Console
- Engagement en redes sociales al compartir
- Tiempo en página
- Tasa de rebote

### Actualizaciones

Revisa y actualiza los meta tags cada:
- 3 meses: Revisar keywords y descripciones
- 6 meses: Actualizar imágenes OG si hay cambios de marca
- Anual: Revisar structured data completo
