# Temario propuesto y cobertura de las transparencias

Propuesta del 2026-12-30, hecha tras leer el texto de las 13 presentaciones de teoría de POO (Ingeniería de la Salud, UMA). Las diapositivas formadas solo por imágenes se han clasificado por su título. Validado como punto de partida el 2026-12-30. La primera versión incluye los capítulos 0 a 13.

**Origen:** T = está en las transparencias · A = se amplía mucho respecto a ellas · N = nuevo.

## Capítulos

| N.º | Capítulo | Origen |
| --- | --- | --- |
| | **Antes de empezar** | |
| 0 | Cómo funciona el curso: tú diseñas, la IA ayuda | T |
| | **Bloque 1. Programar desde cero** | |
| 1 | Tu primer programa: escribir, compilar, ejecutar y leer un error | A |
| 2 | Guardar datos: variables, tipos y expresiones | A |
| 3 | Decidir: `if` y `switch` | A |
| 4 | Repetir: bucles, y mirar por dentro con el depurador | A |
| 5 | Dividir el problema: métodos y parámetros | A |
| 6 | Muchos datos: arrays y matrices | A |
| | **Bloque 2. Pensar en objetos** | |
| 7 | Del problema al modelo: qué merece ser una clase | T |
| 8 | Quién hace qué: responsabilidades y colaboración | T |
| 9 | Del diseño al código: tu primera clase | T |
| 10 | Dos variables, un objeto: referencias y memoria | T |
| 11 | Lo que es de todos: `static`, constantes, paquetes y visibilidad | T |
| 12 | Objetos dentro de objetos: composición y primeras listas | T |
| 13 | Valores con nombre: `enum` y `record` | T |
| | **Bloque 3. Herencia e interfaces** | |
| 14 | Es un…: herencia | T |
| 15 | El mismo mensaje, distinta respuesta: polimorfismo | T |
| 16 | Cuándo no heredar | T |
| 17 | Clases abstractas e interfaces | T |
| 18 | Pasar comportamiento: abstracción funcional y lambdas | T |
| | **Bloque 4. Programas que aguantan** | |
| 19 | Cuando algo falla: excepciones | T |
| 20 | ¿Son iguales? `Object`, `equals` y `hashCode` | T |
| 21 | Texto y envoltorios sin sorpresas | T |
| 22 | Leer y guardar: consola y ficheros | T |
| | **Bloque 5. Colecciones** | |
| 23 | Genéricos, listas, colas e iteradores | T |
| 24 | Sin repetidos: conjuntos | T |
| 25 | Buscar por clave: mapas | T |
| 26 | Poner orden: `Comparable` y `Comparator` | T |
| | **Bloque 6. Trabajar con IA** | |
| 27 | Revisar código Java escrito por una IA | A |
| 28 | De tu diseño a un encargo claro: especificar y comprobar | N |
| 29 | Proyecto final: diseñar, encargar, probar y defender | N |

**Ampliación opcional:** pruebas con JUnit, *streams* y `Optional`, clases selladas y patrones, Git, patrones de diseño básicos, interfaz gráfica.

**Apéndices:** instalar Java y Eclipse, errores frecuentes del compilador y glosario buscable.

Los capítulos 1 a 6 desarrollan lo que hoy está concentrado en la segunda mitad de la sesión 3 y el principio de la 4. Quien ya programa puede empezar en el 7: ningún capítulo se bloquea.

## Cobertura por diapositiva

Los PDF están en [`docs/transparencias/`](../transparencias/README.md), solo en el equipo del autor.

Cada diapositiva tiene al menos un capítulo. «–» indica portada, organización de la asignatura o cierre sin contenido propio.

| Sesión | Diapositivas | Capítulo |
| --- | --- | --- |
| 1 | 1-4 | – |
| 1 | 5-7 | 0, 27 |
| 1 | 8 | 0 |
| 1 | 9 | 1 |
| 1 | 10-16 | 7 |
| 1 | 17 | 7, 27 |
| 1 | 18-23 | 7 |
| 2 | 1-11 | 8 |
| 2 | 12 | 8, 27 |
| 2 | 13 | 8 |
| 3 | 1-3 | 9 |
| 3 | 4-5 | 1, 9 |
| 3 | 6 | 11 |
| 3 | 7-9 | 9 |
| 3 | 10 | 12 |
| 3 | 11-14 | 11 |
| 3 | 15 | 9 |
| 3 | 16-17 | 11 |
| 3 | 18-19 | 10 |
| 3 | 20 | 2, 10 |
| 3 | 21-22 | 2 |
| 3 | 23 | 10, 20 |
| 3 | 24 | 10 |
| 3 | 25 | 5 |
| 3 | 26-27 | 2 |
| 3 | 28 | 11 |
| 3 | 29-31 | 2 |
| 3 | 32 | 5 |
| 3 | 33-38 | 2 |
| 3 | 39-41 | 3 |
| 3 | 42-43 | 4 |
| 3 | 44 | 9 |
| 4 | 1 | 6 |
| 4 | 2 | 2, 21 |
| 4 | 3-4 | 20 |
| 4 | 5-11 | 6 |
| 4 | 12-14 | 12 |
| 4 | 15 | 12, 21 |
| 4 | 16-18 | 13 |
| 4 | 19-20 | 20 |
| 4 | 21-23 | 12 |
| 4 | 24 | 27 |
| 4 | 25 | 12 |
| 5 | 1-6 | 14 |
| 5 | 7 | 11, 14 |
| 5 | 8 | 16 |
| 5 | 9-11 | 14 |
| 5 | 12-16 | 15 |
| 5 | 17 | 14 |
| 5 | 18-20 | 16 |
| 5 | 21 | 15 |
| 6 | 1-17 | 17 |
| 6 | 18-19 | 16, 17 |
| 6.1 | 1-24 | 18 |
| 7 | 1-19 | 19 |
| 8 | 1-2 | 20 |
| 8 | 3 | 11 |
| 8 | 4-8 | 20 |
| 8 | 9-10 | 13 |
| 8 | 11 | 22 |
| 8 | 12-13 | 11 |
| 8 | 14 | 21 |
| 8 | 15 | 22 |
| 8 | 16-19 | 20 |
| 9 | 1-7 | 21 |
| 9 | 8-11 | 21 |
| 9 | 12-13 | 19, 21 |
| 9 | 14-19 | 21 |
| 10 | 1-17 | 22 |
| 11a | 1-8 | 23 |
| 11a | 9-12 | 20 |
| 11a | 13-14 | 24 |
| 11a | 15-17 | 23 |
| 11a | 18-19 | 24 |
| 11a | 20-22 | 23, 24 |
| 11b | 1-8 | 25 |
| 11b | 9-15 | 26 |
| 11b | 16 | 24, 26 |
| 11b | 17 | 25, 26 |
| 11b | 18 | 26 |
| 11b | 19 | 6 |
| 11b | 20 | 26 |
| 11b | 21 | 25 |
| 11b | 22 | 26 |
| 11b | 23-24 | 23, 25 |

## Versión de Java

El material usa lambdas, `switch` con flechas, `record` e `instanceof` con patrón, así que hace falta Java 16 o posterior. La propuesta es Java 25 (LTS). Conviene elegir la misma versión que haya en el laboratorio y en el examen.

Java 25 permite escribir `void main()` sin clase ni `static`. La propuesta es empezar con la forma clásica, la de Eclipse y las transparencias, y contar la corta como curiosidad.

## Criterios para los ejemplos

- La salud da un hilo común, sin exigir conocimientos médicos. Se alterna con otros ámbitos para que el curso sirva a cualquiera.
- El hospital y el festival del campus son buenas historias. Aquí se crean otras, para que el alumnado de la asignatura no encuentre lo mismo dos veces.
- Las prácticas evaluables de la asignatura no se incluyen, ni sus enunciados ni sus soluciones.
