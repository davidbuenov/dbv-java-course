// =============================================================================
// dbv-java-course — Capítulo 15
// Copyright (c) 2026 David Bueno Vallejo
// Licensed under the MIT License. See LICENSE for details.
// Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
// =============================================================================
#import "/comun/bloques.typ": *
#show: base

#capitulo("polimorfismo", "El mismo mensaje, distinta respuesta: polimorfismo", numero: 15, bloque: "Bloque 3. Herencia e interfaces", ensena: ("polimorfismo", "instanceof"), necesita: ("herencia", "override", "listas", "referencias"))

Tienes una caja con juguetes. Aprietas el botón de cada uno: el pato grazna, el tren pita y la muñeca dice «mamá». Tú haces siempre lo mismo. Cada juguete sabe lo suyo.

#codigo("polimorfismo-juguetes", ```java
// Juguete.java
public class Juguete {
    public String sonar() {
        return "...";
    }
}
// Pato.java
public class Pato extends Juguete {
    @Override
    public String sonar() {
        return "cuac";
    }
}
// Tren.java
public class Tren extends Juguete {
    @Override
    public String sonar() {
        return "chuuu";
    }
}
// Main.java
import java.util.List;

public class Main {
    public static void main(String[] args) {
        List<Juguete> caja = List.of(new Pato(), new Tren(), new Juguete());
        for (Juguete j : caja) {
            System.out.println(j.sonar());
        }
    }
}
```, ejecutable: true, salida: "cuac\nchuuu\n...")

El bucle no pregunta de qué tipo es cada juguete. Si mañana llega una trompeta, se escribe la clase `Trompeta` y el bucle *no se toca*. Eso es el *polimorfismo*: un mensaje, muchas respuestas.

(`List.of(…)` crea una lista ya rellena y que no se puede cambiar. Cómoda para ejemplos.)

== Dos tipos para un objeto

```java
Juguete j = new Pato();
```

- El *tipo de la variable* es `Juguete`. Es lo que sabe el compilador. Se llama tipo *estático*.
- El *tipo del objeto* es `Pato`. Es lo que hay de verdad en la memoria. Se llama tipo *dinámico*.

#idea[El tipo de la *variable* decide *qué puedes pedir*. El tipo del *objeto* decide *quién contesta*.]

Casi todas las preguntas de examen sobre este tema se resuelven con esa frase.

#reto("polimorfismo-cual", "predecir", "¿Qué escribe?", codigo: ```java
// Empleado.java
public class Empleado {
    public int horas() {
        return 40;
    }

    public String resumen() {
        return "Trabaja " + horas() + " horas";
    }
}
// Becario.java
public class Becario extends Empleado {
    @Override
    public int horas() {
        return 20;
    }
}
// Main.java
public class Main {
    public static void main(String[] args) {
        Empleado e = new Becario();
        System.out.println(e.resumen());
    }
}
```, respuesta: (imprime: "Trabaja 20 horas"), explicacion: "`resumen()` está escrito en `Empleado`, pero dentro se pide `horas()` a `this`, y ese objeto es un `Becario`. Contesta el objeto, también cuando la pregunta viene de su propia madre.", pistas: ("¿Quién es `this` mientras se ejecuta `resumen()`?",))

#reto("polimorfismo-compila", "senalar", "Una línea no compila. ¿Cuál?", codigo: ```java
class Ave {
    String comer() {
        return "alpiste";
    }
}

class Loro extends Ave {
    String hablar() {
        return "¡hola, guapo!";
    }
}

class Tienda {
    static void probar() {
        Ave a = new Loro();
        System.out.println(a.comer());
        System.out.println(a.hablar());
        Loro b = new Loro();
        System.out.println(b.hablar());
    }
}
```, respuesta: (linea: 17), explicacion: "La variable `a` es de tipo `Ave`, y no todas las aves hablan. El compilador solo mira el tipo de la variable, aunque tú sepas que dentro hay un loro.", pistas: ("El tipo de la variable decide qué puedes pedir.",))

== Cuando de verdad necesitas saberlo: instanceof

A veces hace falta algo que solo tiene un tipo. `instanceof` pregunta y, si acierta, te da una variable ya con el tipo bueno:

#codigo("polimorfismo-instanceof", ```java
// Ave.java
public class Ave {
}
// Loro.java
public class Loro extends Ave {
    public String hablar() {
        return "¡hola, guapo!";
    }
}
// Main.java
public class Main {
    public static void main(String[] args) {
        Ave a = new Loro();
        if (a instanceof Loro l) {
            System.out.println(l.hablar());
        }
        Ave b = new Ave();
        System.out.println(b instanceof Loro);
    }
}
```, ejecutable: true, salida: "¡hola, guapo!\nfalse")

En código anterior a Java 16 verás la forma larga: preguntar y después convertir, `Loro l = (Loro) a;`. Esa conversión sin preguntar antes puede acabar en `ClassCastException`: le has jurado al compilador que era un loro, y era un pingüino.

#ojo[Una ristra de `if (x instanceof Pato) … else if (x instanceof Tren) …` huele mal. Es hacer a mano lo que hace el polimorfismo, y cada tipo nuevo obliga a buscar todas las ristras. Pregúntate si eso no debería ser un método de cada clase.]

#reto("polimorfismo-arreglar", "arreglar", "Este código funciona, pero cada figura nueva obliga a tocar `Medidor`. Quita los `instanceof`: que cada figura sepa calcular su área.\n`Medidor.areaTotal` debe seguir dando la suma, y tiene que servir también para una figura que aún no existe.",
  pistas: ("Pon `area()` en `Figura` y redefínelo en cada hija.", "En `Medidor` queda un bucle que suma `f.area()`."),
  explicacion: "La pregunta «¿qué eres?» se ha convertido en la orden «dime tu área». `Medidor` ya no conoce ninguna figura concreta, y por eso sirve para las que vengan. A `Figura` le ha quedado un `area()` que devuelve 0 y no dice nada: en el capítulo 17 lo arreglamos.")

== Redefinir no es sobrecargar

Se parecen y no tienen nada que ver:

- *Redefinir*: mismo nombre y mismos parámetros, en la hija. Elige el objeto, *al ejecutar*.
- *Sobrecargar*: mismo nombre y parámetros distintos. Elige el compilador, *al compilar*, mirando los tipos de lo que le das.

Si querías redefinir y te sale una sobrecarga sin querer, `@Override` te avisa.

#dialogo(
  ("rust", [A todos los robots les digo lo mismo: «¡A trabajar!».]),
  ("baby", "contento", [Y el soldador suelda, el pintor pinta y yo…]),
  ("rust", [¿Tú?]),
  ("baby", [He redefinido `trabajar()`. Devuelve `"mañana"`.]),
  ("rust", "duda", [¿Y con `@Override`?]),
  ("baby", "contento", [Papá, uno será vago, pero no descuidado.]),
)

== ¿Te fías de la IA?

#reto("polimorfismo-fias", "fias", "Una IA escribe `Descuento` y su hija `DescuentoSocio`, que rebaja un 10 %. La prueba pasa. ¿Te fías?",
  lineas: (3, 5),
  arreglos: (
    (texto: "    @Override\n    public double aplicar(double euros) {\n        return euros * 0.9;\n    }", bien: true, porque: "Ahora tiene los mismos parámetros que en la madre: se redefine, y responde la hija aunque la variable sea `Descuento`."),
    (texto: "    @Override\n    public double aplicar(int euros) {\n        return euros * 0.9;\n    }", porque: "Con `@Override` y otro parámetro no compila. Es justo el aviso que faltaba."),
    (texto: "    public double aplicarSocio(double euros) {\n        return euros * 0.9;\n    }", porque: "Otro nombre, otro método: quien use un `Descuento` seguirá sin rebaja."),
  ),
  pistas: ("Compara los parámetros de `aplicar` en las dos clases.", "La prueba usa una variable `DescuentoSocio` y un número entero. ¿Y con una variable de tipo `Descuento`?"),
  explicacion: "`aplicar(int)` no redefine `aplicar(double)`: lo sobrecarga. Con una variable `Descuento`, el compilador solo conoce el de la madre y cobra sin rebaja. Falta el `@Override`, y esa ausencia era la pista.")

#ejercicio("polimorfismo-envios", "Cuánto cuesta enviarlo",
  enunciado: "`Paquete` tiene un peso en gramos y `coste()` en céntimos: 300 fijos más 1 por cada 10 gramos completos. Escribe:\n- `PaqueteFragil`: cuesta lo mismo más 250.\n- `PaqueteUrgente`: cuesta el doble.\n- En `Furgoneta`, `cargar(paquete)`, `costeTotal()` y `masCaro()`, que devuelve `null` si está vacía.",
  disena: "¿Cuántas veces debería aparecer la palabra `instanceof` en `Furgoneta`?",
  pistas: ("En las hijas, `super.coste()` ya sabe el peso.", "`Furgoneta` tiene un `List<Paquete>` y le caben los tres tipos."))

#pide-ia([«¿Qué ristras de `instanceof` o de `switch` por tipo hay en mi código?»], [Que «simplifique» con conversiones `(Tipo)`. Compilará, y explotará con el primer tipo inesperado.])

#resumen[
  - Una variable de la madre puede guardar un objeto de cualquier hija.
  - La variable decide qué puedes pedir; el objeto decide quién contesta.
  - Polimorfismo: añadir un tipo nuevo sin tocar el código que lo usa.
  - `x instanceof Tipo t` pregunta y convierte sin riesgo. Con moderación.
  - Redefinir se decide al ejecutar; sobrecargar, al compilar.
]
