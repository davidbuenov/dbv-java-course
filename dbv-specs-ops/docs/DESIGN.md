# 🎨 Sistema de Diseño: curso de Java

> **Fase:** `/dbv-spec` · **Estado:** Borrador · **Última Revisión:** 2026-12-30

Colores y tipografías vienen de los temas comunes de las apps DBV (`src/theme/`). No se duplican aquí.

## Visión
Un libro bonito en el que se puede tocar el código, como el de Rust. Para quien empieza: menos cosas en pantalla y una sola acción clara en cada momento.

## Pantalla
- **Izquierda:** índice por bloques con el progreso.
- **Centro:** teoría con retos y diagramas intercalados.
- **Derecha:** editor con una pestaña por clase, y consola.

## Componentes nuevos respecto a Rust
- **Diagrama de memoria:** cada objeto muestra su dirección; las variables que apuntan al mismo objeto repiten el número y la flecha.
- **«¿Te fías de la IA?»:** los cinco pasos visibles, el código recibido y la salida real.
- **Tarjeta de diseño:** clases y responsabilidades del alumno, siempre a mano mientras programa.
- **Qué puedo pedir a la IA:** aviso corto al empezar cada bloque.

## Accesibilidad y movimiento
WCAG 2.2 AA. Correcto e incorrecto, con icono y texto, nunca solo con color. Se respeta `prefers-reduced-motion`.
