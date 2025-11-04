# Requirements Document

## Introduction

Este documento define los requisitos para actualizar el sistema de diseño de Aurora16 desde su estilo actual "Magical and Educational" hacia un nuevo enfoque "Neo-Academia Institucional con acento IA". El objetivo es transformar la identidad visual para reflejar una base sobria institucional académica, donde el morado #8627E5 se reserva exclusivamente para acciones de IA, insights y sugerencias, mientras que el negro/graphite se convierte en el color primario que transmite autoridad institucional.

## Glossary

- **Design System**: Sistema de diseño que incluye tokens, componentes, helpers y documentación visual
- **Design Tokens**: Variables de diseño (colores, tipografía, espaciado) definidas en `config/design_tokens.rb`
- **Steering File**: Archivo de guía en `.kiro/steering/` que documenta estándares y convenciones
- **Helper Methods**: Métodos Ruby en `app/helpers/design_system_helper.rb` que generan clases CSS
- **AI Components**: Componentes específicos para funcionalidades de inteligencia artificial (insights, sugerencias)
- **Primary Color**: Color principal usado para botones primarios y acciones principales
- **AI Color**: Color morado #8627E5 reservado exclusivamente para elementos de IA
- **Institutional Style**: Estilo visual sobrio y académico con tipografía serif para títulos
- **Flat 2.0**: Estilo de diseño plano con sombras suaves y bordes finos

## Requirements

### Requirement 1

**User Story:** Como desarrollador de Aurora16, quiero actualizar el steering del sistema de diseño para reflejar la nueva identidad Neo-Academia Institucional, de modo que todos los desarrolladores sigan las nuevas guías visuales consistentemente.

#### Acceptance Criteria

1. WHEN el desarrollador lee el archivo `.kiro/steering/design-system.md`, THE Design System SHALL documentar el estilo Neo-Academia Institucional con todas sus reglas y principios
2. THE Design System SHALL especificar que el color primario es negro/graphite (#0f172a o slate-900) para transmitir autoridad institucional
3. THE Design System SHALL especificar que el morado #8627E5 se usa exclusivamente para acciones de IA, insights y sugerencias
4. THE Design System SHALL documentar la tipografía serif para titulares y sans-serif para UI
5. THE Design System SHALL documentar el uso de whitespacing amplio, bordes finos y sombras suaves (Flat 2.0)

### Requirement 2

**User Story:** Como desarrollador, quiero que los design tokens reflejen la nueva paleta de colores institucional, para que los componentes usen automáticamente los colores correctos.

#### Acceptance Criteria

1. WHEN se actualiza `config/design_tokens.rb`, THE Design Tokens SHALL definir el color primario como negro/graphite (slate-900)
2. THE Design Tokens SHALL mantener el morado #8627E5 como color específico llamado "ai" o "ai-accent"
3. THE Design Tokens SHALL incluir una paleta de grises institucionales (slate) como base neutral
4. THE Design Tokens SHALL definir sombras suaves apropiadas para el estilo Flat 2.0
5. THE Design Tokens SHALL incluir tokens específicos para efectos de IA (glow suave, blur controlado)

### Requirement 3

**User Story:** Como desarrollador, quiero que la configuración de Tailwind CSS aplique los nuevos tokens y estilos, para que las clases CSS reflejen la identidad Neo-Academia Institucional.

#### Acceptance Criteria

1. WHEN se actualiza `app/assets/tailwind/application.css`, THE Tailwind Configuration SHALL aplicar los nuevos design tokens como variables CSS
2. THE Tailwind Configuration SHALL configurar tipografía serif para headings y sans-serif para body
3. THE Tailwind Configuration SHALL definir animaciones suaves (fade-up) sin bounces
4. THE Tailwind Configuration SHALL incluir clases para efectos de IA (glow suave, blur)
5. THE Tailwind Configuration SHALL mantener soporte para prefers-reduced-motion

### Requirement 4

**User Story:** Como desarrollador, quiero que los helper methods generen clases CSS correctas para el nuevo estilo, para que los componentes se rendericen con la identidad Neo-Academia Institucional.

#### Acceptance Criteria

1. WHEN se llama `button_classes(variant: :primary)`, THE Helper Method SHALL generar clases para un botón negro/graphite
2. WHEN se llama `button_classes(variant: :ai)`, THE Helper Method SHALL generar clases para un botón morado #8627E5
3. THE Helper Methods SHALL generar clases con sombras suaves apropiadas para Flat 2.0
4. THE Helper Methods SHALL incluir método para generar clases de componentes AI (insights, badges)
5. THE Helper Methods SHALL mantener compatibilidad con variantes semánticas (success, warning, error)

### Requirement 5

**User Story:** Como desarrollador, quiero componentes visuales específicos para elementos de IA, para implementar fácilmente panels de insights y badges de IA con el estilo correcto.

#### Acceptance Criteria

1. THE Design System SHALL incluir un componente "AI Insight Panel" con borde fino, sombra suave y glow morado controlado
2. THE Design System SHALL incluir un componente "AI Badge" con fondo morado claro para identificar funcionalidades de IA
3. THE Design System SHALL incluir un componente "AI Button" con fondo morado #8627E5 y sombra característica
4. THE AI Components SHALL limitar el uso de glow a máximo 1 spot por vista
5. THE AI Components SHALL usar animaciones fade-up suaves sin bounces

### Requirement 6

**User Story:** Como desarrollador, quiero patrones de diseño documentados para layouts comunes, para implementar consistentemente la interfaz Neo-Academia Institucional.

#### Acceptance Criteria

1. THE Design System SHALL documentar el patrón "Hero Editorial" (izquierda mensaje institucional, derecha panel IA)
2. THE Design System SHALL documentar el patrón "AI Insight Panel" con sugerencias y botón morado para aplicar
3. THE Design System SHALL documentar el uso de chips/badges IA en morado claro
4. THE Design System SHALL documentar reglas de spacing amplio entre secciones
5. THE Design System SHALL incluir ejemplos visuales de cada patrón

### Requirement 7

**User Story:** Como desarrollador, quiero reglas claras sobre qué evitar en el diseño, para no romper la coherencia visual Neo-Academia Institucional.

#### Acceptance Criteria

1. THE Design System SHALL especificar que no se debe usar morado como primary global
2. THE Design System SHALL especificar que no se deben usar efectos neon o brillo agresivo
3. THE Design System SHALL especificar que no se debe saturar con animaciones
4. THE Design System SHALL especificar que el glow y blur solo se usan en componentes IA
5. THE Design System SHALL especificar que se debe mantener un tono de precisión académica

### Requirement 8

**User Story:** Como desarrollador, quiero que la documentación visual del sistema de diseño muestre ejemplos del nuevo estilo, para entender cómo aplicar correctamente la identidad Neo-Academia Institucional.

#### Acceptance Criteria

1. THE Design System Documentation SHALL incluir ejemplos de botones primarios negros y botones AI morados
2. THE Design System Documentation SHALL incluir ejemplos de tipografía serif en títulos y sans en UI
3. THE Design System Documentation SHALL incluir ejemplos de AI Insight Panels con el glow correcto
4. THE Design System Documentation SHALL incluir ejemplos de spacing amplio y sombras suaves
5. THE Design System Documentation SHALL incluir ejemplos de animaciones fade-up
