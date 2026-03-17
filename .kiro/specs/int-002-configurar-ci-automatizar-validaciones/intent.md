# Intent Original

**INTENT ID:** INT-002

**CATEGORÍA:** INFRAESTRUCTURA / BASE TÉCNICA

**NOMBRE DEL INTENT:** Configurar CI para automatizar validaciones

## NECESIDAD / PROBLEMA

Actualmente no existe una validación automática y consistente sobre los cambios que se integran al código. Esto genera riesgo de introducir errores, incumplimientos de estilo, vulnerabilidades en dependencias y cambios que rompan pruebas existentes.

## OBJETIVO DEL INTENT

Implementar un pipeline de CI en GitHub Actions que ejecute validaciones automáticas sobre cada cambio para aumentar la confianza en la integración del código y reducir regresiones técnicas.

## ALCANCE

- Configurar GitHub Actions en el repositorio.
- Ejecutar lint automáticamente.
- Ejecutar pruebas automatizadas automáticamente.
- Ejecutar validaciones de seguridad sobre dependencias.
- Hacer visible el resultado de las validaciones en cada ejecución.
- Fallar el pipeline ante cualquier vulnerabilidad detectada, incumplimiento de estilo o falla de pruebas.

## NO INCLUYE

- CD o despliegue automático a ambientes.
- Refactorización masiva de código existente.
- Corrección de todos los hallazgos históricos previos.
- Pruebas manuales.
- Escaneo de seguridad más allá de dependencias, salvo que luego se defina explícitamente.

## CRITERIOS DE ACEPTACIÓN

- Existe un workflow de GitHub Actions configurado y versionado en el repositorio.
- El workflow se ejecuta automáticamente ante cambios en eventos definidos.
- El workflow ejecuta lint y falla si detecta incumplimientos.
- El workflow ejecuta pruebas automatizadas y falla si alguna prueba no pasa.
- El workflow ejecuta un escaneo de vulnerabilidades sobre dependencias.
- El workflow falla ante cualquier vulnerabilidad detectada, sin excepción por severidad.
- El resultado de cada ejecución queda visible en GitHub Actions para el equipo.
- Un cambio que no pase estas validaciones no debe considerarse listo para integración.

## EVIDENCIA ESPERADA

- Archivo de workflow de GitHub Actions en el repositorio.
- Ejecución exitosa del pipeline con un cambio válido.
- Evidencia de falla del pipeline ante: lint roto, prueba fallida y dependencia vulnerable.
- Historial visible de ejecuciones y resultados en GitHub Actions.

## NOTAS TÉCNICAS

- Herramienta de CI definida: GitHub Actions.
- El pipeline debe bloquear ante cualquier vulnerabilidad detectada en dependencias.
- Definir herramientas concretas de lint, testing y escaneo de seguridad según el stack. **POR DEFINIR**
- Definir eventos de disparo del workflow, por ejemplo push y pull_request. **POR DEFINIR**
- Considerar optimizaciones de tiempo de ejecución para no afectar excesivamente el ciclo de desarrollo.
