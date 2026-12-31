// =============================================================================
// dbv-java-course — Capítulo 25
// Copyright (c) 2026 David Bueno Vallejo
// Licensed under the MIT License. See LICENSE for details.
// Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
// =============================================================================
#import "/comun/bloques.typ": *
#show: base

#capitulo("mapas", "Buscar por clave: mapas", numero: 25, bloque: "Bloque 5. Colecciones", ensena: ("mapas",), necesita: ("conjuntos", "listas", "equals-propio", "composicion"))

En el capítulo 12, `buscar("S-07")` recorría toda la lista mirando códigos. Con veinte sillas da igual. Con cien mil referencias, y buscando mil veces al día, no.

Un *mapa* guarda parejas: una *clave* y su *valor*. Como un diccionario: buscas la palabra y te da la definición, sin leer las demás.

#codigo("mapas-basico", ```java
import java.util.HashMap;
import java.util.Map;

public class Telefonos {
    public static void main(String[] args) {
        Map<String, String> agenda = new HashMap<>();
        agenda.put("Omar", "600 000 001");
        agenda.put("Eva", "600 000 002");
        agenda.put("Omar", "600 000 003");
        System.out.println(agenda.get("Omar"));
        System.out.println(agenda.get("Sara"));
        System.out.println(agenda.containsKey("Eva"));
        System.out.println(agenda.size());
    }
}
```, ejecutable: true, salida: "600 000 003\nnull\ntrue\n2")

`Map<String, String>` lleva dos tipos: el de la clave y el del valor. Fíjate en dos cosas:

- Cada clave aparece *una sola vez*. El segundo `put("Omar", …)` ha *sustituido* al primero, sin avisar.
- Preguntar por una clave que no está da `null`.

#diagrama("mapas-d1", "Un mapa apunta a sus valores", (
  (leyenda: "El mapa en @3 relaciona la clave S-07 con el objeto @1 y la clave M-02 con el objeto @2. La variable silla apunta también a @1: es el mismo material, no una copia.", stack: ((titulo: "main"), ("porCodigo", "@3"), ("silla", "@1")), heap: ((dir: "@1", clase: "Material", campos: (("peso", "14.5"),)), (dir: "@2", clase: "Material", campos: (("peso", "0.8"),)), (dir: "@3", clase: "HashMap", campos: (("\"S-07\"", "@1"), ("\"M-02\"", "@2"))))),
))

== El null que viene

#reto("mapas-null", "predecir", "¿Qué escribe? Si falla antes de escribir nada, responde «falla».", codigo: ```java
import java.util.HashMap;
import java.util.Map;

public class Existencias {
    public static void main(String[] args) {
        Map<String, Integer> cantidad = new HashMap<>();
        cantidad.put("vendas", 12);
        System.out.println(cantidad.getOrDefault("gasas", 0) + cantidad.get("vendas"));
    }
}
```, respuesta: (imprime: "12"), explicacion: "`getOrDefault` da el valor o, si no está, el que tú digas: 0 + 12. Con `get(\"gasas\")` habría salido `null` y, al sumarlo, un `NullPointerException`.", pistas: ("`getOrDefault(clave, valor)`: ¿qué hace cuando no encuentra la clave?",))

== Contar cosas

Es el uso más repetido de los mapas. Clave: la cosa. Valor: cuántas van.

#codigo("mapas-contar", ```java
import java.util.List;
import java.util.Map;
import java.util.TreeMap;

public class Averias {
    public static void main(String[] args) {
        List<String> partes = List.of("rueda", "freno", "rueda", "asiento", "rueda");
        Map<String, Integer> veces = new TreeMap<>();
        for (String p : partes) {
            veces.put(p, veces.getOrDefault(p, 0) + 1);
        }
        System.out.println(veces);
    }
}
```, ejecutable: true, salida: "{asiento=1, freno=1, rueda=3}")

«Lo que llevara, o 0 si es la primera vez, más uno». Apréndete esa línea. Verás también su versión corta, `veces.merge(p, 1, Integer::sum)`, que hace lo mismo.

== Recorrer un mapa

Un mapa no se recorre directamente. Se le pide una de sus tres caras:

#codigo("mapas-recorrer", ```java
import java.util.Map;
import java.util.TreeMap;

public class Precios {
    public static void main(String[] args) {
        Map<String, Integer> precios = new TreeMap<>(Map.of("vendas", 3, "gasas", 2, "tiritas", 1));
        for (String producto : precios.keySet()) {
            System.out.print(producto + " ");
        }
        System.out.println();
        int total = 0;
        for (int precio : precios.values()) {
            total += precio;
        }
        System.out.println(total);
        for (Map.Entry<String, Integer> par : precios.entrySet()) {
            System.out.println(par.getKey() + " -> " + par.getValue());
        }
    }
}
```, ejecutable: true, salida: "gasas tiritas vendas \n6\ngasas -> 2\ntiritas -> 1\nvendas -> 3")

`keySet()` da las claves, `values()` los valores y `entrySet()` las parejas. Si necesitas las dos cosas, `entrySet()`.

Igual que con los conjuntos: `HashMap` no promete orden, `LinkedHashMap` respeta el de llegada y `TreeMap` ordena por clave.

== Qué sirve de clave

Las claves se buscan como en un conjunto, con `hashCode` y `equals`. Valen las mismas reglas: tienen que saber compararse y *no deben cambiar*. `String`, los números, los `enum` y los `record` son claves excelentes. Un `Material` con datos que cambian, no.

== Un valor puede ser una lista

¿Los préstamos de cada persona? Una clave, muchos valores. Es decir, una clave y *una lista*:

#codigo("mapas-listas", ```java
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.TreeMap;

public class PorPersona {
    public static void main(String[] args) {
        String[][] prestamos = {{"Omar", "S-07"}, {"Eva", "M-02"}, {"Omar", "M-05"}};
        Map<String, List<String>> porPersona = new TreeMap<>();
        for (String[] p : prestamos) {
            if (!porPersona.containsKey(p[0])) {
                porPersona.put(p[0], new ArrayList<>());
            }
            porPersona.get(p[0]).add(p[1]);
        }
        System.out.println(porPersona);
    }
}
```, ejecutable: true, salida: "{Eva=[M-02], Omar=[S-07, M-05]}")

La primera vez que aparece alguien hay que darle una lista vacía. `porPersona.computeIfAbsent(p[0], k -> new ArrayList<>()).add(p[1])` resume las cuatro líneas en una: «si no está, créalo; en cualquier caso, dámelo».

#reto("mapas-elegir", "modelar", "¿Qué colección elegirías?",
  opciones: ("List", "Set", "Map", "Queue"),
  piezas: (
    (texto: "Las canciones de un disco", acepta: ("List",), porque: ("List": "El orden importa y podría haber una repetida.", "Set": "Perderías el orden del disco.", "Map": "¿Cuál sería la clave? El número de pista… que es justo lo que da una lista.", "Queue": "No se consumen al escucharlas.")),
    (texto: "El precio de cada producto por su código de barras", acepta: ("Map",), porque: ("List": "Tendrías que recorrerla en cada compra.", "Set": "Un conjunto no relaciona una cosa con otra.", "Map": "Clave: el código. Valor: el precio.", "Queue": "Nadie está esperando turno.")),
    (texto: "Los documentos pendientes de imprimir", acepta: ("Queue",), porque: ("List": "Sirve, pero no dice que se respeta el turno.", "Set": "Dos copias del mismo documento son dos trabajos.", "Map": "No buscas por clave: quieres el siguiente.", "Queue": "El primero que llega es el primero que sale.")),
    (texto: "Las matrículas autorizadas de un garaje", acepta: ("Set",), porque: ("List": "Funciona, más despacio y con posibles repetidas.", "Set": "Sin repetidas, y solo preguntas si está o no.", "Map": "No hay un segundo dato que guardar.", "Queue": "No hay turnos.")),
  ),
  explicacion: "Pregúntate qué le vas a pedir: ¿el tercero?, ¿si está?, ¿el de esta clave?, ¿el siguiente?")

#dialogo(
  ("rust", [¿Dónde está la llave del 13?]),
  ("baby", [En el cajón de las llaves.]),
  ("rust", [Hay cuatrocientas en ese cajón.]),
  ("baby", "contento", [Pues empieza por la primera, y vas mirando.]),
  ("rust", "serio", [Hijo, para eso se inventaron los ganchos con número.]),
)

== ¿Te fías de la IA?

#reto("mapas-fias", "fias", "Una IA escribe `Votos.ganador(votos)`, que devuelve el nombre más votado. La prueba pasa. ¿Te fías?",
  lineas: (9, 9),
  arreglos: (
    (texto: "            cuenta.put(v, cuenta.getOrDefault(v, 0) + 1);", bien: true, porque: "Suma uno a lo que ya llevaba."),
    (texto: "            cuenta.put(v, cuenta.get(v) + 1);", porque: "La primera vez que sale un nombre, `get` da `null` y explota."),
    (texto: "            cuenta.put(v, cuenta.size() + 1);", porque: "Cuenta cuántos nombres distintos van, no los votos de cada uno."),
  ),
  pistas: ("¿Qué valor queda tras el segundo voto a la misma persona?", "La prueba solo tiene una candidatura."),
  explicacion: "`put(v, 1)` guarda siempre un 1: el segundo voto sustituye al primero. Todas las candidaturas empatan a uno y gana cualquiera. Con un solo nombre no se nota. Un mapa *sustituye*, no acumula: acumular es cosa tuya.")

#ejercicio("mapas-almacen", "El almacén, otra vez",
  enunciado: "¿Recuerdas el `Almacen` del capítulo 12? Cámbiale la lista por un mapa *por código*. Desde fuera debe comportarse igual y mejor:\n- `guardar(material)`: si el código ya existe, `IllegalArgumentException` y no cambia nada;\n- `buscar(codigo)`: el material o `null`, sin recorrer nada;\n- `cuantosPorTipo()`: un mapa ordenado con cuántos hay de cada tipo.",
  disena: "¿Qué métodos públicos cambian de aspecto al cambiar la colección de dentro? ¿Qué te dice eso?",
  pistas: ("`Map<String, Material>`, con el código como clave.", "`containsKey` antes del `put`.", "Para contar: `values()` y la línea de contar."))

#ejercicio("mapas-palabras", "Las palabras de un texto",
  enunciado: "En `Palabras`:\n- `frecuencias(texto)`: cuántas veces sale cada palabra, en minúsculas y ordenadas. Las palabras se separan por cualquier cosa que no sea una letra;\n- `porInicial(texto)`: para cada inicial, el conjunto ordenado de sus palabras.",
  disena: "Los dos métodos empiezan igual. ¿Qué parte común puedes sacar?",
  pistas: ("`texto.toLowerCase().split(\"[^\\\\p{L}]+\")` parte por todo lo que no sean letras.", "Puede salir un trozo vacío al principio: sáltalo.", "`Map<Character, Set<String>>`."))

#pide-ia([«En esta clase busco mucho por código. ¿Qué cambiaría si uso un mapa? ¿Qué me complica?»], [Un mapa de mapas de listas. Cuando lo veas, seguramente falta una clase.])

#resumen[
  - Un mapa relaciona claves únicas con valores. `put` sustituye.
  - `get` da `null` si no está; `getOrDefault` evita el susto.
  - Contar: `m.put(k, m.getOrDefault(k, 0) + 1)`.
  - Se recorre por `keySet()`, `values()` o `entrySet()`.
  - Las claves necesitan `equals` y `hashCode`, y no deben cambiar.
]
