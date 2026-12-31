// =============================================================================
// dbv-java-course — Los errores de Java, explicados en español
// Copyright (c) 2026 David Bueno Vallejo
// Licensed under the MIT License. See LICENSE for details.
// Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
// =============================================================================
//
// `javac` y la máquina virtual hablan en inglés. La consola enseña siempre su mensaje original, y este catálogo añade
// qué quiere decir, dónde mirar y qué capítulo lo explica. Los `$1`, `$2`… son trozos del propio mensaje.
//
// `scripts/curso/verificar.mjs` comprueba que todo error que provoca un reto del curso tiene explicación aquí.
//
// @spec REQ-12

(() => {
  'use strict';

  /** Errores al compilar. El orden importa: gana el primero que encaja. */
  const COMPILAR = [
    [/^'(.)' expected$/, 'Falta «$1»', 'Java esperaba un `$1` justo en ese punto. Suele faltar al final de la línea señalada o de la anterior.', 'primer-programa'],
    [/^'(.+)' or '(.+)' expected$/, 'Falta «$1» o «$2»', 'En ese punto solo puede ir `$1` o `$2`. Mira si la línea anterior quedó sin terminar.', 'primer-programa'],
    [/^(.+) expected$/, 'Java esperaba otra cosa', 'En ese punto tenía que haber $1. Casi siempre es una palabra o un símbolo que falta justo antes.', 'primer-programa'],
    [/^unclosed string literal$/, 'Texto sin cerrar', 'Un texto empieza y acaba con comillas dobles en la misma línea. Falta la comilla del final.', 'primer-programa'],
    [/^unclosed character literal$/, 'Comillas simples para un texto', 'Las comillas simples guardan una sola letra, como `\'a\'`. Para un texto usa comillas dobles.', 'variables'],
    [/^empty character literal$/, 'Carácter vacío', 'Entre comillas simples tiene que haber exactamente una letra.', 'variables'],
    [/^reached end of file while parsing$/, 'Falta cerrar una llave', 'Se acabó el fichero y quedaba algún `{` sin su `}`. Cuenta las llaves de dentro hacia fuera.', 'primer-programa'],
    [/^class, interface, enum, or record expected$/, 'Hay código fuera de la clase', 'Suele sobrar una llave `}` antes de esa línea: la clase se cerró demasiado pronto.', 'primer-programa'],
    [/^compact source file does not have main method/, 'Hay código fuera de la clase', 'Java ha encontrado un método fuera de cualquier clase. Suele sobrar una llave `}` antes de esa línea.', 'primer-programa'],
    [/^illegal start of expression$/, 'Ahí no puede empezar una expresión', 'Falta algo justo antes: un valor, un paréntesis de cierre o la llave que cierra el método anterior.', 'primer-programa'],
    [/^illegal start of type$/, 'Instrucción fuera de un método', 'Las instrucciones van dentro de un método. En el cuerpo de la clase solo caben atributos y métodos.', 'primera-clase'],
    [/^not a statement$/, 'Eso no es una instrucción', 'Es un valor suelto que no hace nada. Quizá querías guardarlo con `=`, imprimirlo o llamar a un método con `( )`.', 'variables'],
    [/^'else' without 'if'$/, '`else` sin su `if`', 'El `if` anterior ya se había cerrado. Mira si hay un `;` después de la condición o si faltan llaves.', 'decisiones'],
    [/^orphaned (.+)$/, '`$1` fuera de lugar', 'Esa palabra solo tiene sentido dentro de un `switch`.', 'decisiones'],
    [/^class (\S+) is public, should be declared in a file named (\S+)$/, 'El fichero no se llama como la clase', 'La clase pública `$1` tiene que estar en un fichero llamado `$2`, con las mismas mayúsculas.', 'primer-programa'],
    [/^duplicate class: (\S+)$/, 'La clase está dos veces', 'Hay dos definiciones de `$1`. Borra una o cámbiale el nombre.', 'primera-clase'],
    [/^variable (\S+) is already defined in (.+)$/, 'La variable ya existe', '`$1` ya está declarada ahí. Si quieres cambiar su valor, escribe `$1 = …` sin repetir el tipo.', 'variables'],
    [/^method (\S+) is already defined in (.+)$/, 'El método ya existe', 'Ya hay un `$1` con los mismos parámetros. Cambia los parámetros o borra el repetido.', 'metodos'],
    [/^variable (\S+) might not have been initialized$/, 'Variable sin valor', '`$1` está declarada, pero hay un camino en el que llega aquí sin valor. Dale uno antes de usarla.', 'variables'],
    [/^variable (\S+) not initialized in the default constructor$/, 'Atributo `final` sin valor', '`$1` es `final`: el constructor tiene que darle valor.', 'static-paquetes'],
    [/^cannot assign a value to final variable (\S+)$/, 'No se puede cambiar un `final`', '`$1` se declaró `final`: recibe su valor una sola vez.', 'static-paquetes'],
    [/^variable (\S+) might already have been assigned$/, 'No se puede cambiar un `final`', '`$1` es `final` y aquí podría recibir un segundo valor.', 'static-paquetes'],
    [/^incompatible types: possible lossy conversion from (\S+) to (\S+)$/, 'Se perderían datos', 'Un `$1` no cabe siempre en un `$2`. Cambia el tipo de la variable o, si aceptas perder información, escribe `($2)` delante.', 'variables'],
    [/^incompatible types: (\S+) cannot be converted to boolean$/, 'La condición no es verdadera ni falsa', 'Una condición tiene que dar `true` o `false`. Para comparar se usa `==`, no `=`.', 'decisiones'],
    [/^incompatible types: unexpected return value$/, 'Devuelve algo y no debería', 'El método es `void` (o un constructor): no puede devolver un valor.', 'metodos'],
    [/^incompatible types: missing return value$/, 'Falta el valor que devuelve', 'El método promete devolver algo: después de `return` tiene que ir un valor.', 'metodos'],
    [/^incompatible types: (.+) cannot be converted to (.+)$/, 'Los tipos no encajan', 'Has puesto un valor de tipo `$1` donde hace falta uno de tipo `$2`.', 'variables'],
    [/^incompatible types: (.+)$/, 'Los tipos no encajan', 'El valor no es del tipo que hace falta en ese punto.', 'variables'],
    [/^bad operand types? for (?:binary|unary) operator '(.+)'$/, 'Ese operador no vale para esos valores', '`$1` no sabe trabajar con los tipos que hay a sus lados. Mira de qué tipo es cada uno.', 'variables'],
    [/^incomparable types: (.+) and (.+)$/, 'No se pueden comparar', 'Un `$1` y un `$2` no se comparan con `==`: nunca podrían ser iguales.', 'referencias'],
    [/^missing return statement$/, 'Hay un camino sin `return`', 'El método promete devolver un valor, pero puede llegar al final sin hacerlo. Revisa cada `if` y cada bucle.', 'metodos'],
    [/^unreachable statement$/, 'Esa línea no se ejecuta nunca', 'Lo que hay justo antes (un `return`, un `break` o un bucle sin fin) impide llegar hasta ella.', 'metodos'],
    [/^cannot return a value from method whose result type is void$/, 'Devuelve algo y no debería', 'El método es `void`: no puede devolver un valor.', 'metodos'],
    [/^'void' type not allowed here$/, 'Ese método no devuelve nada', 'Estás usando como valor el resultado de un método `void`, y no hay ninguno.', 'metodos'],
    [/^(?:method|constructor) (\S+) in (?:class|record|interface|enum) (\S+) cannot be applied to given types;?$/, 'Los argumentos no coinciden', '`$1` no recibe eso. Compara cuántos valores le pasas, en qué orden y de qué tipo, con los parámetros que declara.', 'metodos'],
    [/^no suitable (method|constructor) found for (.+)$/, 'Los argumentos no coinciden', 'Existe algo con ese nombre, pero ninguna versión acepta `$2`.', 'metodos'],
    [/^non-static (method|variable) (.+) cannot be referenced from a static context$/, 'Hace falta un objeto', '`$2` pertenece a cada objeto y lo estás usando desde un método `static`, como `main`. Crea un objeto con `new` y úsalo a través de él.', 'static-paquetes'],
    [/^(\S+) has private access in (\S+)$/, '`$1` es privado', 'Solo se puede usar dentro de `$2`. Pídeselo al objeto con uno de sus métodos públicos.', 'primera-clase'],
    [/^(\S+) has protected access in (\S+)$/, '`$1` está protegido', 'Solo lo ven `$2`, sus clases hijas y las clases de su mismo paquete.', 'herencia'],
    [/^(\S+) is not public in (\S+); cannot be accessed from outside package$/, 'No se ve desde otro paquete', '`$1` no es `public`: solo lo ven las clases del mismo paquete.', 'static-paquetes'],
    [/^package (\S+) does not exist$/, 'No existe ese paquete', 'Java no encuentra `$1`. Revisa el `import`, letra a letra.', 'static-paquetes'],
    [/^cannot find symbol$/, 'No conoce ese nombre', 'Java no encuentra lo que marca `symbol:`. Puede estar mal escrito (las mayúsculas cuentan), sin declarar, declarado dentro de otras llaves o sin su `import`.', 'variables'],
    [/^array required, but (.+) found$/, 'Eso no es un array', 'Los corchetes `[ ]` solo sirven con arrays, y eso es un `$1`.', 'arrays'],
    [/^(?:int|char|double|boolean|long) cannot be dereferenced$/, 'Un valor simple no tiene métodos', 'Los tipos `int`, `double`, `char` o `boolean` no son objetos: no se les puede poner un punto detrás.', 'variables'],
    [/^(\S+) is not abstract and does not override abstract method (\S+) in (\S+)$/, 'Falta un método', '`$1` se compromete a tener `$2`, que viene de `$3`, y no lo tiene. Comprueba el nombre y los parámetros.', 'interfaces'],
    [/^(\S+) is abstract; cannot be instantiated$/, 'No se puede crear', '`$1` es abstracta o una interfaz: no se hace `new` de ella, sino de una clase que la complete.', 'interfaces'],
    [/^method does not override or implement a method from a supertype$/, 'No sobrescribe nada', 'Con `@Override` prometes que ese método viene de la clase padre o de una interfaz, y no hay ninguno igual. Revisa nombre y parámetros.', 'herencia'],
    [/^cannot inherit from final (\S+)$/, 'Esa clase no admite hijas', '`$1` es `final`: no se puede heredar de ella.', 'cuando-no-heredar'],
    [/^(\S+) in (\S+) cannot override (\S+) in (\S+)$/, 'No se puede sobrescribir así', 'La versión de la hija no es compatible con la del padre. Mira debajo el motivo: más restringida, otro tipo o el padre es `final`.', 'herencia'],
    [/^(\S+) in (\S+) cannot implement (\S+) in (\S+)$/, 'No cumple la interfaz', 'El método existe, pero no como lo pide la interfaz. Lo más habitual es que falte `public`.', 'interfaces'],
    [/^unreported exception (\S+); must be caught or declared to be thrown$/, 'Excepción sin atender', 'Esa llamada puede fallar con `$1` y Java obliga a decidir: atraparla con `try`/`catch` o avisar con `throws`.', 'excepciones'],
    [/^exception (\S+) is never thrown in body of corresponding try statement$/, 'Ese `catch` no hace falta', 'Nada de lo que hay en el `try` puede lanzar `$1`.', 'excepciones'],
    [/^exception (\S+) has already been caught$/, 'El `catch` llega tarde', '`$1` ya la atrapa un `catch` anterior más general. Pon primero los más concretos.', 'excepciones'],
    [/^local variables referenced from (?:a lambda expression|an inner class) must be final or effectively final$/, 'La lambda usa una variable que cambia', 'Una lambda solo puede usar variables locales que no se modifican después de recibir su valor.', 'lambdas'],
    [/^the switch (?:expression|statement) does not cover all possible input values$/, 'Al `switch` le faltan casos', 'Hay valores que no llevan a ningún resultado. Añade los casos que faltan o un `default`.', 'decisiones'],
    [/^duplicate case label$/, 'Caso repetido', 'El mismo valor aparece en dos `case`.', 'decisiones'],
    [/^(?:break|continue) outside (?:of loop|switch or loop)/, 'Fuera de un bucle', 'Solo tiene sentido dentro de un bucle (o de un `switch`).', 'bucles'],
    [/^unexpected type$/, 'Eso no se puede usar ahí', 'Mira `required` y `found`. Suele pasar al asignar a algo que no es una variable o al escribir `<int>` en lugar de `<Integer>`.', 'composicion'],
    [/^integer number too large/, 'Número demasiado grande', 'No cabe en un `int`. Usa `long` y una `L` al final del número.', 'variables'],
    [/^illegal character: '(.+)'$/, 'Carácter que Java no entiende', 'Hay un `$1` que no pertenece al lenguaje. Suele llegar al copiar código de un documento, con comillas tipográficas.', 'primer-programa'],
    [/^illegal escape character$/, 'Barra invertida dentro de un texto', 'En un texto, `\\` empieza una combinación especial. Para escribir una barra pon dos.', 'texto'],
    [/^invalid method declaration; return type required$/, 'Falta el tipo que devuelve', 'Todo método dice qué devuelve, aunque sea `void`. Si querías un constructor, tiene que llamarse como la clase.', 'primera-clase'],
    [/^call to (super|this) must (?:be first statement in|only appear in)/, '`$1(…)` fuera de sitio', 'La llamada a `$1(…)` solo puede ir en un constructor.', 'herencia'],
  ];

  /** Excepciones al ejecutar: nombre simple → explicación. */
  const EJECUTAR = {
    ArithmeticException: ['División entre cero', 'Se ha dividido un entero entre 0. Comprueba el divisor antes de dividir.', 'variables'],
    ArrayIndexOutOfBoundsException: ['Fuera del array', 'Se ha pedido una posición que no existe. Un array de tamaño 5 tiene posiciones de la 0 a la 4.', 'arrays'],
    StringIndexOutOfBoundsException: ['Fuera del texto', 'Se ha pedido una posición que el texto no tiene. La última es `length() - 1`.', 'texto'],
    IndexOutOfBoundsException: ['Fuera de la lista', 'Se ha pedido una posición que la lista no tiene. La última es `size() - 1`.', 'composicion'],
    NegativeArraySizeException: ['Tamaño negativo', 'Un array no puede tener un número negativo de posiciones.', 'arrays'],
    NullPointerException: ['No hay ningún objeto', 'Se ha intentado usar una variable que vale `null`. El mensaje dice cuál es. Averigua por qué no recibió un objeto.', 'referencias'],
    ClassCastException: ['No es de ese tipo', 'Se ha convertido un objeto a un tipo que no es el suyo. Pregunta antes con `instanceof`.', 'polimorfismo'],
    NumberFormatException: ['Ese texto no es un número', 'Se ha intentado convertir a número un texto que no lo es. El mensaje enseña el texto.', 'texto'],
    InputMismatchException: ['Se esperaba otro dato', 'El programa pidió un número y recibió otra cosa.', 'ficheros'],
    NoSuchElementException: ['No queda nada que leer', 'Se ha pedido un elemento (o una línea) cuando ya no había.', 'ficheros'],
    ConcurrentModificationException: ['La colección cambió mientras se recorría', 'No se puede añadir ni borrar dentro de un `for` que la recorre. Usa `removeIf` o un iterador.', 'listas'],
    UnsupportedOperationException: ['Esa colección no se puede cambiar', 'La lista (o el conjunto, o el mapa) es de solo lectura, como las que crea `List.of`.', 'listas'],
    IllegalArgumentException: ['Argumento no válido', 'Un método ha rechazado el valor que recibió. El mensaje dice por qué.', 'excepciones'],
    IllegalStateException: ['Ahora no se puede', 'El objeto no está en condiciones de hacer lo que se le pide.', 'excepciones'],
    StackOverflowError: ['Un método que se llama sin parar', 'Un método se llama a sí mismo sin llegar nunca a terminar. Falta la condición que lo detiene.', 'metodos'],
    OutOfMemoryError: ['Se acabó la memoria', 'El programa ha creado demasiados objetos sin soltarlos. Suele ser un bucle que no termina.', 'referencias'],
    NoSuchFileException: ['No existe el fichero', 'Java no encuentra el fichero. Comprueba el nombre y la carpeta.', 'ficheros'],
    FileNotFoundException: ['No existe el fichero', 'Java no encuentra el fichero. Comprueba el nombre y la carpeta.', 'ficheros'],
  };

  const rellenar = (texto, m) => texto.replace(/\$(\d)/g, (_, n) => m[Number(n)] ?? '');

  /** `{titulo, texto, capitulo}` de un mensaje de `javac`, o `null` si no está en el catálogo. */
  function explicarCompilacion(mensaje) {
    let resultado = null;
    for (const [patron, titulo, texto, capitulo] of COMPILAR) {
      const m = resultado ? null : patron.exec(mensaje);
      if (m) resultado = { titulo: rellenar(titulo, m), texto: rellenar(texto, m), capitulo };
    }
    return resultado;
  }

  /**
   * La excepción que paró el programa: `{tipo, mensaje, ruta, linea}`. La línea es la primera de la traza que está en
   * `ficheros` (los del alumno): lo demás es código de Java o del curso.
   */
  function leerExcepcion(salida, ficheros) {
    const texto = String(salida ?? '');
    const m = /^Exception in thread "[^"]*" ([\w.$]+)(?:: ([^\r\n]*))?/m.exec(texto);
    let resultado = null;
    if (m) {
      const nombres = new Map(ficheros.map((f) => [f.ruta.slice(f.ruta.lastIndexOf('/') + 1), f.ruta]));
      const sitio = [...texto.matchAll(/^\s*at [^\n(]*\(([^():\n]+\.java):(\d+)\)/gm)].find((s) => nombres.has(s[1]));
      resultado = { tipo: m[1].split(/[.$]/).at(-1), mensaje: m[2] ?? '', ruta: sitio ? nombres.get(sitio[1]) : null, linea: sitio ? Number(sitio[2]) : null };
    }
    return resultado;
  }

  function explicarExcepcion(tipo) {
    const dato = EJECUTAR[tipo];
    return dato ? { titulo: dato[0], texto: dato[1], capitulo: dato[2] } : null;
  }

  const CAPITULOS = [...new Set([...COMPILAR.map((c) => c[3]), ...Object.values(EJECUTAR).map((e) => e[2])])];
  globalThis.DBVErroresJava = Object.freeze({ explicarCompilacion, explicarExcepcion, leerExcepcion, CAPITULOS });
})();
