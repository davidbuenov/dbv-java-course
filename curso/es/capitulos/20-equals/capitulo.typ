// =============================================================================
// dbv-java-course — Capítulo 20
// Copyright (c) 2026 David Bueno Vallejo
// Licensed under the MIT License. See LICENSE for details.
// Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
// =============================================================================
#import "/comun/bloques.typ": *
#show: base

#capitulo("equals", "¿Son iguales? equals y hashCode", numero: 20, bloque: "Bloque 4. Programas que aguantan", ensena: ("equals-propio",), necesita: ("referencias", "override", "instanceof", "record"), adelanta: ("conjuntos",))

Lola apunta una silla con código `S-07`. Luego pregunta si `S-07` está en la lista, y el programa dice que no. La silla está ahí. ¿Quién miente?

#codigo("equals-problema", ```java
// Material.java
public class Material {
    private final String codigo;

    public Material(String codigo) {
        this.codigo = codigo;
    }
}
// Main.java
import java.util.ArrayList;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        List<Material> lista = new ArrayList<>();
        lista.add(new Material("S-07"));
        System.out.println(lista.contains(new Material("S-07")));
    }
}
```, ejecutable: true, salida: "false")

Nadie. `contains` va preguntando con `equals`, y el `equals` que toda clase hereda de `Object` hace lo mismo que `==`: compara direcciones. Hay dos `new`, así que son dos objetos distintos. Si para ti dos materiales con el mismo código *son el mismo*, se lo tienes que contar a Java.

== Primero decide; luego programa

¿Qué significa «iguales» en tu problema? No es una pregunta de Java:

#reto("equals-criterio", "modelar", "¿Cuándo son «el mismo»?",
  opciones: ("si coincide un identificador", "si coinciden todos los datos", "solo si es el mismo objeto"),
  piezas: (
    (texto: "Dos fichas de una persona", acepta: ("si coincide un identificador",), porque: ("si coincide un identificador": "Puede cambiar de teléfono y sigue siendo ella.", "si coinciden todos los datos": "Al corregir una errata en su nombre se convertiría en otra persona.", "solo si es el mismo objeto": "Cada vez que se lea del fichero sería alguien distinto.")),
    (texto: "Dos coordenadas (3, 4)", acepta: ("si coinciden todos los datos",), porque: ("si coincide un identificador": "Una coordenada no tiene identificador: es sus números.", "si coinciden todos los datos": "Es exactamente lo que hace un `record`.", "solo si es el mismo objeto": "(3, 4) es (3, 4), venga de donde venga.")),
    (texto: "Dos ventanas abiertas del mismo programa", acepta: ("solo si es el mismo objeto",), porque: ("si coincide un identificador": "Aunque se llamen igual, cerrar una no cierra la otra.", "si coinciden todos los datos": "Dos ventanas idénticas siguen siendo dos.", "solo si es el mismo objeto": "Aquí el `equals` de fábrica es el correcto: no toques nada.")),
  ),
  explicacion: "Identificador, contenido o identidad. Ninguna herramienta puede elegir por ti, porque depende de lo que represente la clase.")

== Escribirlo

#codigo("equals-bien", ```java
// Material.java
public class Material {
    private final String codigo;
    private final double peso;

    public Material(String codigo, double peso) {
        this.codigo = codigo;
        this.peso = peso;
    }

    @Override
    public boolean equals(Object otro) {
        return otro instanceof Material m && codigo.equals(m.codigo);
    }

    @Override
    public int hashCode() {
        return codigo.hashCode();
    }
}
// Main.java
import java.util.List;

public class Main {
    public static void main(String[] args) {
        List<Material> lista = List.of(new Material("S-07", 14.5));
        System.out.println(lista.contains(new Material("S-07", 0)));
        System.out.println(new Material("S-07", 1).equals("S-07"));
        System.out.println(new Material("S-07", 1).equals(null));
    }
}
```, ejecutable: true, salida: "true\nfalse\nfalse")

Pieza a pieza:

- El parámetro es `Object`, no `Material`. Si pones `Material`, no redefines: *sobrecargas*, y las listas no lo usarán. `@Override` te avisa.
- `otro instanceof Material m` descarta de una vez los `null` y lo que no sea un material, y te deja `m` con el tipo bueno.
- `m.codigo` se puede leer aunque sea `private`: estamos dentro de `Material`.

== ¿Y ese hashCode?

Imagina que buscas un abrigo en un guardarropa con mil perchas. Mirarlas una a una es lento. Si el abrigo se cuelga según un *número calculado a partir de él*, vas directamente a esa percha.

Eso es `hashCode()`: un número que resume el objeto. Lo usan las colecciones de los capítulos 24 y 25 para encontrar cosas deprisa. Funciona con una sola condición:

#idea[*Si dos objetos son iguales, su `hashCode` tiene que ser igual.* Por eso los dos métodos van siempre juntos y usan los *mismos atributos*.]

Al revés no hace falta: dos objetos distintos pueden coincidir en número. Es una percha con dos abrigos, y se distinguen con `equals`.

#reto("equals-hash", "predecir", "Este `Punto` redefine `equals`, pero su `hashCode` sigue siendo el de fábrica. ¿Qué escribe la última línea? Un `HashSet` es una colección que no admite repetidos.", codigo: ```java
// Punto.java
public class Punto {
    private final int x;

    public Punto(int x) {
        this.x = x;
    }

    @Override
    public boolean equals(Object o) {
        return o instanceof Punto p && x == p.x;
    }

    @Override
    public int hashCode() {
        return System.identityHashCode(this);
    }
}
// Main.java
import java.util.HashSet;
import java.util.Set;

public class Main {
    public static void main(String[] args) {
        Set<Punto> puntos = new HashSet<>();
        puntos.add(new Punto(1));
        puntos.add(new Punto(1));
        System.out.println(puntos.size());
    }
}
```, respuesta: (imprime: "2"), explicacion: "(`System.identityHashCode` da el número que tendría sin redefinir nada; está escrito para que se vea.) Los dos puntos son iguales, pero sus números son distintos. El conjunto mira en la percha del segundo, no encuentra nada y lo cuelga. Tiene dos iguales y no lo sabe.", pistas: ("¿En qué percha busca al segundo?", "Si no mira en la percha correcta, no llega a preguntar `equals`."))

Con varios atributos, `Objects.hash` hace la mezcla:

```java
return Objects.hash(calle, numero);   // java.util.Objects
```

== Las reglas del juego

Las colecciones dan por hecho que tu `equals` se porta bien:

- *Simétrico*: si A es igual a B, B es igual a A.
- *Transitivo*: si A es igual a B y B a C, A es igual a C.
- *Estable*: mientras no cambien los datos, no cambia la respuesta.

«Son iguales si se parecen en menos de 1 kilo» suena razonable y rompe la segunda: 10 se parece a 10.9, y 10.9 a 11.8, pero 10 no se parece a 11.8.

#ojo[Eclipse y las IA generan `equals` usando *todos* los atributos salvo que digas otra cosa. Compila y tiene muy buen aspecto. Para una persona con DNI está mal: al cambiar de teléfono sería otra. Elige tú los atributos.]

Y recuerda el atajo: si lo que cuenta son todos los datos y no cambian, usa un `record` y no escribas nada.

#dialogo(
  ("rust", [Han traído a un robot idéntico a ti. Mismas tuercas, misma abolladura.]),
  ("baby", "susto", [¡Pero yo soy yo!]),
  ("rust", [Según `==`, sin duda.]),
  ("baby", "duda", [¿Y según `equals`?]),
  ("rust", [Depende de quién lo haya escrito.]),
  ("baby", "serio", [Pues que ponga el número de serie, y que lo ponga ya.]),
)

== ¿Te fías de la IA?

#reto("equals-fias", "fias", "Una IA añade `equals` y `hashCode` a `Contacto`: dos contactos son el mismo si tienen el mismo correo, sin distinguir mayúsculas. ¿Te fías?",
  lineas: (15, 15),
  arreglos: (
    (texto: "        return correo.toLowerCase().hashCode();", bien: true, porque: "Los que son iguales sin mirar las mayúsculas dan ahora el mismo número."),
    (texto: "        return nombre.hashCode();", porque: "Usa un dato que `equals` no mira: el mismo correo con otro nombre daría otro número."),
    (texto: "        return super.hashCode();", porque: "Es el número de fábrica: distinto para cada objeto."),
  ),
  pistas: ("La prueba comprueba `equals`. ¿Y la regla que une los dos métodos?", "¿Qué `hashCode` tienen `EVA@x.es` y `eva@x.es`?"),
  explicacion: "`equals` ignora las mayúsculas y `hashCode` no. Son iguales con números distintos: en un conjunto aparecerían los dos. Los dos métodos tienen que mirar los datos *de la misma manera*, no solo los mismos datos.")

#ejercicio("equals-socio", "El mismo socio",
  enunciado: "`Socio` tiene número, nombre y teléfono, y el teléfono cambia. Dos socios son el mismo si tienen el *mismo número*. Añade `equals`, `hashCode` y `toString` («1003 Omar»).",
  disena: "¿Qué pasaría si `equals` usara también el teléfono y alguien lo cambiara?",
  pistas: ("Los `int` se comparan con `==`.", "Para un `int`, el propio número sirve como `hashCode`."))

#ejercicio("equals-fraccion", "Medios y cuartos",
  enunciado: "Para `Fraccion`, 1/2 y 2/4 son iguales. El denominador nunca es 0 ni negativo: el constructor lanza `IllegalArgumentException`.\nEscribe `equals` y `hashCode`. Si dejas la fracción simplificada al construirla, el resto sale solo.",
  disena: "¿Es mejor guardar lo que te dan y complicar `equals`, o guardar siempre la forma más simple?",
  pistas: ("El método `mcd` te lo damos: máximo común divisor.", "Divide los dos por el mcd en el constructor.", "Con las dos ya simplificadas, son iguales si coinciden numerador y denominador."))

#pide-ia([«Este es mi criterio de igualdad: (…). Dame casos que lo pongan a prueba».], [«Genera equals y hashCode», sin decir el criterio. Elegirá uno, y no te avisará.])

#resumen[
  - De fábrica, `equals` compara direcciones.
  - Decide tú qué significa «iguales»: identificador, contenido o identidad.
  - `@Override public boolean equals(Object otro)` con `instanceof`.
  - Iguales → mismo `hashCode`. Los dos métodos, siempre juntos.
  - Si cuentan todos los datos y no cambian, `record`.
]
