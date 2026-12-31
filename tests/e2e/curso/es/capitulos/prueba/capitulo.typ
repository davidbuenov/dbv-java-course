// Capítulo de prueba de los bancos de navegador (scripts/e2e). No forma parte del curso.
#import "/comun/bloques.typ": *
#show: base
#capitulo("prueba", "Capítulo de prueba", numero: 1, bloque: "Bloque de prueba", ensena: ("programa", "imprimir", "variables", "metodos", "return", "operadores", "clases", "static", "tipos", "if", "comparar"))

Un programa es una lista de *órdenes* y se lee de arriba abajo.

#codigo("prueba-c1", ```java
public class Hola {
    public static void main(String[] args) {
        System.out.println("hola desde Java");
    }
}
```, ejecutable: true, salida: "hola desde Java")

#reto("prueba-r1", "predecir", "¿Compila `Hola`?", codigo: ```java
public class Hola {
    public static void main(String[] args) {
        int n = "tres";
    }
}
```, respuesta: (compila: false), pistas: ("Mira el tipo de `n`.",), explicacion: "Un texto no cabe en un `int`.")

Los métodos devuelven un valor.

#ejercicio("prueba-e1", "Suma dos números", enunciado: "Completa `sumar`.", pistas: ("Usa `+`.",))

Ahora, la memoria.

#diagrama("prueba-d1", "Una variable", (
  (leyenda: "Antes: n vale 1", stack: ((titulo: "main"), ("n", "1"))),
  (leyenda: "Después: n vale 2", stack: ((titulo: "main"), ("n", "2"))),
))

#dialogo(
  ("baby", [Yo ya lo sabía.]),
  ("rust", "serio", [Entonces explícalo.]),
)

#reto("prueba-fias", "fias", "La IA dice: «precio para grupos, probado». La regla: desde 10 personas, 9 € cada una; si no, 12 €. ¿Te fías?",
  lineas: (3, 3),
  arreglos: (
    (texto: "        if (personas == 10) {", porque: "Solo arregla el 10."),
    (texto: "        if (personas >= 10) {", bien: true, porque: "Incluye el 10."),
  ),
  pistas: ("Prueba con 10.",),
  explicacion: "Fallaba justo en el borde: con 10 personas.")

Para acabar, reparte.

#reto("prueba-modelar", "modelar", "¿Con qué tipo guardarías cada dato?",
  opciones: ("int", "double"),
  piezas: (
    (texto: "Cuántas sillas hay", acepta: ("int",), porque: ("int": "Se cuentan.", "double": "¿Media silla?")),
    (texto: "Lo que pesa una", acepta: ("double",), porque: ("int": "Perderías los decimales.", "double": "Se mide.")),
  ),
  explicacion: "Lo que se cuenta, `int`; lo que se mide, `double`.")

Fin.
