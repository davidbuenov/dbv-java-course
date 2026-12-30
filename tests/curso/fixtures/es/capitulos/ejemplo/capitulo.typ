#import "/comun/bloques.typ": *
#show: base
#capitulo("ejemplo", "Capítulo de prueba", numero: 1, bloque: "Bloque de prueba", ensena: ("programa", "imprimir", "variables", "metodos", "return", "operadores"))

Un programa es una lista de órdenes.

#codigo("ejemplo-c1", ```java
public class Hola {
    public static void main(String[] args) {
        System.out.println("hola");
    }
}
```, ejecutable: true, salida: "hola")

#nota-profe[Una nota.]

#reto("ejemplo-r1", "predecir", "¿Qué imprime?", codigo: ```java
public class Hola {
    public static void main(String[] args) {
        System.out.println(2 + 3);
    }
}
```, respuesta: (imprime: "5"), explicacion: "Suma.")

Los métodos devuelven un valor.

#dialogo(
  ("baby", [Yo ya lo sabía.]),
  ("rust", "serio", [Entonces explícalo.]),
)

#ejercicio("ejemplo-e1", "Suma dos números", enunciado: "Completa `sumar`.")

Ahora, la memoria.

#diagrama("ejemplo-d1", "Una variable", (
  (leyenda: "Antes", stack: ((titulo: "main"), ("n", "1"))),
  (leyenda: "Después", stack: ((titulo: "main"), ("n", "2"))),
))

Fin.
