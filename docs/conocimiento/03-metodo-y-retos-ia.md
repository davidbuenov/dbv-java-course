# Método y retos de IA

Recoge lo que ya funciona en el campus de POO 2026-27 y en el curso de Rust.

> **Tú diseñas. La IA ayuda. Tú respondes de cada línea.**

## Los cinco pasos

| Paso | Qué se hace | Papel de la IA |
| --- | --- | --- |
| 1. Comprende | Qué hace falta y qué no puede ocurrir | Aclara dudas |
| 2. Diseña | Clases, responsabilidades y UML | Ninguno: este paso es siempre del alumno |
| 3. Programa | Lo pasa a Java | Resuelve dudas o ayuda con un método |
| 4. Comprueba | Pruebas y depurador; busca el caso que lo rompe | Propone casos. El alumno decide si sirven |
| 5. Explica | Qué hace y por qué | Hace preguntas |

Si no sabes explicarlo, no lo entregues.

En la vida profesional se podrá pedir a la IA un diseño, y entonces importa darle contexto y reglas. En el curso el diseño lo hace el alumno, porque sin saber hacerlo no podrá juzgar el que reciba.

## Cómo entra la IA: poco a poco

| Bloque | Qué puede hacer el alumno con la IA | Qué aprende a supervisar |
| --- | --- | --- |
| 1. Programar desde cero | Pedir que le explique un error o un concepto | Si la explicación coincide con lo que hace el programa |
| 2. Objetos | Pedir objeciones a su diseño | Clases que lo hacen todo, *setters* sin control |
| 3. Herencia | Comparar dos soluciones | Herencia usada solo para reutilizar |
| 4. Programas que aguantan | Pedir casos de prueba | Errores ocultos, recursos sin cerrar |
| 5. Colecciones | Pedir un método a partir de su diseño | La colección elegida, `equals` y `hashCode` |
| 6. Trabajar con IA | Encargar código con una especificación propia | Todo lo anterior, sobre un programa completo |

## El reto «¿Te fías de la IA?»

Uno por bloque como mínimo. La IA entrega un código que parece correcto y funciona en el caso fácil. El alumno:

1. **Decide:** ¿lo aceptarías?
2. **Revisa:** señala la línea con el problema.
3. **Prueba:** elige la prueba que lo rompe y ve la salida.
4. **Corrige:** escoge el arreglo. Los otros parecen razonables, pero dejan parte del fallo.
5. **Explica:** lo cuenta con sus palabras.

Los seis del campus: Un cohete sin planos (inicio), La clase que lo hace todo (POO), El escenario que era artista (herencia), La compra que nunca fallaba (excepciones), El cartel incompleto (ficheros) y Entró dos veces (colecciones). Su código se comprobó con Java real.

En la app el paso 3 mejora: la prueba la **escribe** el alumno y se ejecuta de verdad.

## Tipos de reto

| Tipo | Origen | Cómo se comprueba |
| --- | --- | --- |
| Predecir | Rust | Contra la salida real |
| Señalar | Rust | Contra el compilador o la línea marcada |
| Arreglar | Rust | Pasan las pruebas |
| Explicar | Rust | El tutor, opcional. Sin IA, se compara con una explicación modelo |
| **Romper** | Nuevo | La prueba del alumno falla con el código de la IA y pasa con la solución correcta |
| **Modelar** | Nuevo | Se clasifica (clase, atributo, ninguna) y se ve el razonamiento de cada opción |
| **Repartir** | Nuevo | Se asigna cada tarea a la clase responsable y se ve qué cambia si el diseño es otro |

En modelar y repartir puede haber varias respuestas válidas. La app explica consecuencias y no pone una única solución como correcta cuando no lo es.

## Ver la memoria

Lo que más aclara en clase es ver en el depurador la dirección de cada objeto. Los diagramas de memoria muestran esa dirección en cada caja, y dos variables que apuntan al mismo objeto muestran el mismo número. Se avisa de que el número es ilustrativo y cambia en cada ejecución.

## Reglas del tutor

- Primero una pista, después la explicación y la solución solo si se pide expresamente.
- No propone clases ni responsabilidades: pregunta y señala consecuencias.
- Usa solo lo visto hasta ese capítulo.
- Explica el error del compilador en español y cita el mensaje original.
- El curso se puede completar sin IA.
