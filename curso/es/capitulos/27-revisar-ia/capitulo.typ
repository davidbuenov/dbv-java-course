// =============================================================================
// dbv-java-course — Capítulo 27
// Copyright (c) 2026 David Bueno Vallejo
// Licensed under the MIT License. See LICENSE for details.
// Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
// =============================================================================
#import "/comun/bloques.typ": *
#show: base

#capitulo("revisar-ia", "Revisar código Java escrito por una IA", numero: 27, bloque: "Bloque 6. Trabajar con IA", ensena: ("pruebas",), necesita: ("excepciones", "equals-propio", "mapas", "comparar", "ficheros"))

Llevas veintiséis capítulos resolviendo «¿Te fías?». Si miras atrás, casi todos los fallos se parecían: compilaban, tenían buen aspecto y *pasaban la primera prueba*. No es casualidad. Una IA escribe lo que suele ir después, y lo que suele ir después casi siempre está bien. Ese «casi» es tu trabajo.

#idea[*Tú respondes de cada línea que entregas*, la hayas tecleado tú o no. Si no sabes explicarla, todavía no es tuya.]

== El orden de revisión

Leer código ajeno de arriba abajo cansa y no encuentra gran cosa. Ve por capas, y para en cuanto una falle:

+ *¿Resuelve lo que pedí?* Vuelve a leer tu encargo, no el código. Lo que falta no se ve mirando lo que hay.
+ *¿El reparto es el mío?* Clases que no diseñaste, una que lo hace todo, herencia para ahorrar líneas.
+ *¿Se puede romper desde fuera?* Atributos sin `private`, listas entregadas tal cual, *setters* que saltan reglas.
+ *¿Qué pasa en los bordes?* Cero, uno, el último, repetidos, vacío, `null`.
+ *¿Qué calla?* `catch` vacíos, valores inventados, casos que no contempla y no te dice.
+ *¿Lo entiendo?* Si una línea no la sabes explicar, pregúntala o cámbiala.

== El álbum de fallos

#table(
  columns: (auto, 1fr, auto),
  table.header([Señal], [Qué comprobar], [Capítulo]),
  [`==` entre textos u objetos], [¿Valores o direcciones?], [10],
  [`static` en un atributo], [Prueba con dos objetos.], [11],
  [`return lista;`], [Modifica lo que te devuelve y mira si cambia dentro.], [12],
  [`extends ArrayList`], [¿Qué más puertas has heredado?], [16],
  [Falta un `@Override`], [Ponlo. Si deja de compilar, no redefinía nada.], [14],
  [`catch (…) { }`], [Provoca ese fallo. ¿Quién se entera?], [19],
  [`equals` sin `hashCode`], [Mételo en un `HashSet`.], [20],
  [`writeString`], [Guarda dos veces.], [22],
  [`remove(i)` en un `for`], [Dos seguidos que haya que borrar.], [23],
  [`a - b` en un comparador], [Decimales cercanos y números enormes.], [26],
)

Haz tu propio álbum. Cada persona tiene un fallo favorito, y el tuyo no estará en esta tabla.

== Primera revisión: ¿qué hay que probar?

#reto("revisar-bordes", "modelar", "Una IA te da `maximoRetraso(prestamos)`: los días del préstamo que más se ha pasado de plazo. ¿Qué te dice cada prueba?",
  opciones: ("imprescindible", "aporta poco", "no se puede probar así"),
  piezas: (
    (texto: "Una lista vacía", acepta: ("imprescindible",), porque: ("imprescindible": "Es el borde clásico. Además obliga a decidir qué debe salir, y quizá no lo habías pensado.", "aporta poco": "Es donde fallan más métodos que buscan un máximo.", "no se puede probar así": "Basta con `List.of()`.")),
    (texto: "Tres préstamos con 5, 12 y 8 días", acepta: ("imprescindible",), porque: ("imprescindible": "El caso normal también hay que tenerlo, con el máximo en medio para que no acierte por casualidad.", "aporta poco": "Sin un caso normal no sabes ni si hace lo básico.", "no se puede probar así": "Es la prueba más sencilla.")),
    (texto: "Lo mismo, con 6, 13 y 9 días", acepta: ("aporta poco",), porque: ("imprescindible": "¿Qué fallo encontraría esta que no encuentre la anterior?", "aporta poco": "Es la misma prueba con otros números. Diez así dan tranquilidad falsa.", "no se puede probar así": "Se puede. No merece la pena.")),
    (texto: "Todos dentro de plazo", acepta: ("imprescindible",), porque: ("imprescindible": "¿Sale 0? ¿Un número negativo? Es un caso muy real: ojalá sea el habitual.", "aporta poco": "Un máximo mal hecho puede dar aquí -3 días de retraso.", "no se puede probar así": "Una lista de préstamos recientes y listo.")),
    (texto: "«Que el código sea bonito»", acepta: ("no se puede probar así",), porque: ("imprescindible": "Importa, y no se comprueba con una prueba.", "aporta poco": "Importa bastante, pero se mira leyendo.", "no se puede probar así": "Eso lo juzgas leyendo. Las pruebas miran lo que *hace*.")),
  ),
  explicacion: "Una prueba es buena si puede *fallar por un motivo que las demás no detectan*.")

== Segunda: un código que calla

#reto("revisar-fias-buscar", "fias", "Encargaste: «Devuelve el teléfono de un socio. *Si el socio no existe, lanza `IllegalArgumentException`*». Llega esto, con su prueba. ¿Te fías?",
  lineas: (12, 12),
  arreglos: (
    (texto: "        if (!telefonos.containsKey(nombre)) {\n            throw new IllegalArgumentException(\"No hay ningún socio llamado \" + nombre);\n        }\n        return telefonos.get(nombre);", bien: true, porque: "Hace lo que decía el encargo y el mensaje dice a quién se buscaba."),
    (texto: "        return telefonos.get(nombre);", porque: "Devuelve `null`, que tampoco es lo que pediste. Alguien tropezará con él más adelante."),
    (texto: "        if (telefonos.get(nombre).isBlank()) {\n            throw new IllegalArgumentException(\"Sin teléfono\");\n        }\n        return telefonos.get(nombre);", porque: "Si no existe, `get` da `null` y `isBlank()` lanza un `NullPointerException`. Es una excepción, pero no la pedida."),
  ),
  pistas: ("Vuelve al encargo y léelo frase a frase.", "¿Qué frase no aparece en el código?"),
  explicacion: "Devolver «desconocido» es *inventarse una decisión y no contártelo*. Con ese texto alguien intentará llamar por teléfono. Este fallo se encuentra releyendo el encargo: el código, por sí solo, parece razonable.")

== Tercera: demasiado código

A veces funciona y tampoco lo quieres. Pediste sumar los precios de una lista:

#codigo("revisar-exceso", ```java
// CalculadoraDePreciosFactory.java
import java.util.List;

public class CalculadoraDePreciosFactory {
    private static CalculadoraDePreciosFactory instancia;

    public static CalculadoraDePreciosFactory getInstancia() {
        if (instancia == null) {
            instancia = new CalculadoraDePreciosFactory();
        }
        return instancia;
    }

    public int calcular(List<Integer> precios) {
        return precios.stream().mapToInt(Integer::intValue).sum();
    }
}
// Main.java
import java.util.List;

public class Main {
    public static void main(String[] args) {
        System.out.println(CalculadoraDePreciosFactory.getInstancia().calcular(List.of(3, 5)));
        System.out.println(sumar(List.of(3, 5)));
    }

    static int sumar(List<Integer> precios) {
        int total = 0;
        for (int p : precios) {
            total += p;
        }
        return total;
    }
}
```, ejecutable: true, salida: "8\n8")

Los dos dan 8. El primero trae una clase con nombre de mueble de oficina, un objeto único que nadie pidió y dos piezas que quizá no sepas explicar. *Cada línea de más es una línea que tendrás que mantener y defender.* Pedir «más simple, sin clases nuevas» es una corrección tan válida como señalar un error.

#reto("revisar-romper", "romper", "La IA ha escrito `Prestamos.maximoRetraso(dias, plazo)`: recibe cuántos días lleva fuera cada préstamo y devuelve cuántos días se ha pasado el peor. Si nadie se ha pasado, 0. Escribe la comprobación que la rompe.",
  pistas: ("Relee la última frase del encargo.", "¿Qué sale si todos llevan menos días que el plazo?"),
  explicacion: "Con todos en plazo devuelve un número negativo: «-25 días de retraso». El encargo decía 0. No es un despiste al programar, sino una frase del encargo que se quedó sin código.")

#reto("revisar-fias-bien", "fias", "Última. «`Turnos.repartir(personas, turnos)`: reparte las personas por orden entre los turnos, empezando otra vez cuando se acaban». ¿Te fías?",
  pistas: ("Haz la lista de bordes: menos personas que turnos, ninguna persona, un solo turno.", "Pruébalos antes de decidir."),
  explicacion: "Está bien, y ahora lo sabes *porque lo has probado*, no por la pinta. Desconfiar de todo es tan poco útil como fiarse de todo: el objetivo es saber cuándo tienes razones.")

#dialogo(
  ("baby", "contento", [La IA dice que el código está perfecto.]),
  ("rust", [¿Quién lo escribió?]),
  ("baby", [La IA.]),
  ("rust", "duda", [¿Y quién lo revisó?]),
  ("baby", "duda", [… También la IA.]),
  ("rust", "serio", [Yo también saqué sobresaliente en todos los exámenes que me corregí.]),
)

== Lo que no se le cuenta

Lo que escribes en una IA en la nube sale de tu ordenador. No pegues datos personales de nadie, contraseñas, ni código de una empresa que no te haya dado permiso. Para pedir ayuda basta un ejemplo inventado: «Omar, 600 000 001» reproduce el mismo error que la lista de verdad.

#ejercicio("revisar-reserva", "Arregla lo que te han dado",
  enunciado: "Encargo: «`Reservas` guarda qué persona tiene cada sala. `reservar(sala, persona)` devuelve `false` *sin cambiar nada* si la sala ya está ocupada. `liberar(sala)` devuelve si estaba ocupada. `ocupadas()` da las salas ocupadas en orden alfabético, *en una copia*».\nEl código que hay es de una IA. Compila y tiene *tres* fallos. Encuéntralos y arréglalos.",
  disena: "Escribe tres columnas: frase del encargo, línea que la cumple, prueba que lo demuestra. Los huecos son los fallos.",
  pistas: ("`put` sustituye: ¿cuándo se comprueba si estaba ocupada?", "`remove` de un mapa devuelve el valor que quita, o `null`.", "`keySet()` de un `HashMap`: ¿tiene orden?, ¿es una copia?"))

#pide-ia([Una segunda opinión *concreta*: «Este es el encargo y este el código. ¿Qué frase del encargo no se cumple?».], [«¿Está bien?». Tiende a darte la razón.])

#resumen[
  - El código de una IA suele fallar en los bordes y en lo que calla.
  - Empieza por releer el encargo, no el código.
  - Una buena prueba puede fallar por un motivo que las otras no ven.
  - Que funcione no basta: también tiene que ser tuyo, y simple.
  - Comprobar y concluir que está bien también es revisar.
]
