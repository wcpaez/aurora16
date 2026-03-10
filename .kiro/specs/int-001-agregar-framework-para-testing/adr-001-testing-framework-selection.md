# ADR-001: Testing Framework Selection

## Context

El sistema Aurora16 requiere incorporar pruebas automatizadas para validar el comportamiento del código y reducir riesgos al introducir cambios, especialmente aquellos asistidos por IA. Se evaluaron dos opciones principales dentro del ecosistema Rails:

1. **Minitest** (framework nativo de Rails)
2. **RSpec** (framework ampliamente adoptado en la industria)

### Minitest

**Ventajas**:
- Framework por defecto en Rails, integración nativa
- Sintaxis más cercana a Ruby estándar
- Menor overhead y footprint de memoria
- Configuración más simple
- Excelente rendimiento

**Desventajas**:
- Sintaxis menos expresiva para describir comportamiento
- Ecosistema de herramientas más limitado
- Menos orientado a BDD (Behavior-Driven Development)
- Menor adopción en proyectos Rails modernos

### RSpec

**Ventajas**:
- Sintaxis expresiva y orientada a BDD
- DSL (Domain-Specific Language) que describe comportamiento de forma natural
- Ecosistema amplio de herramientas y extensiones
- Mayor adopción en la comunidad Rails
- Mejor soporte para testing de comportamiento
- Documentación extensa y ejemplos abundantes
- Integración con herramientas modernas (FactoryBot, Shoulda Matchers, etc.)

**Desventajas**:
- Requiere configuración adicional
- Curva de aprendizaje inicial para sintaxis DSL
- Ligeramente más lento que Minitest (diferencia mínima en proyectos pequeños/medianos)

## Decision

Se adopta **RSpec** como framework principal de testing para el proyecto Aurora16.

## Rationale

1. **Sintaxis más expresiva para comportamiento**: RSpec permite escribir tests que leen como especificaciones de comportamiento, facilitando la comprensión del propósito de cada test.

2. **Ecosistema más amplio de herramientas**: RSpec tiene mejor integración con herramientas modernas como FactoryBot, Shoulda Matchers, SimpleCov, y otras que mejoran la experiencia de testing.

3. **Mejor adopción en la comunidad Rails**: La mayoría de proyectos Rails modernos y recursos de aprendizaje utilizan RSpec, facilitando la incorporación de nuevos desarrolladores y la búsqueda de soluciones.

4. **Mejor soporte para BDD**: El enfoque de Behavior-Driven Development se alinea mejor con la metodología de desarrollo del proyecto, donde se priorizan las especificaciones de comportamiento sobre la implementación técnica.

5. **Documentación viva**: Los tests escritos en RSpec sirven como documentación ejecutable del comportamiento del sistema, facilitando el entendimiento del código.

6. **Facilita testing asistido por IA**: La sintaxis expresiva de RSpec es más fácil de generar y entender para herramientas de IA, mejorando la productividad en la creación de tests.

## Consequences

### Positivas

- El directorio `test/` será reemplazado por `spec/` siguiendo las convenciones de RSpec
- Se utilizará `rspec-rails` como gem principal
- Se configurará integración con CI/CD para ejecutar la suite de tests
- Los generadores de Rails se adaptarán a RSpec mediante configuración
- Tests más legibles y mantenibles a largo plazo
- Mejor experiencia de desarrollo con herramientas modernas
- El equipo conoce la sintaxis DSL de RSpec

### Negativas

- Configuración inicial más compleja que Minitest
- Dependencia adicional en el Gemfile
- Ligeramente más lento que Minitest (impacto mínimo en proyecto actual)

### Mitigaciones

- Documentar patrones comunes de RSpec en la guía de testing
- Proporcionar ejemplos de tests para diferentes componentes
- Configurar RSpec con opciones de rendimiento optimizadas
- Incluir documentación de referencia rápida para el equipo

## Status

**Aceptado** - 2026-03-10

## Notes

Esta decisión se toma en la fase inicial de incorporación de testing al proyecto. Si en el futuro se identifican problemas significativos de rendimiento o mantenibilidad, se puede reconsiderar, aunque el costo de migración sería considerable una vez establecida la suite de tests.
