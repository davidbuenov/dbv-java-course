// =============================================================================
// dbv-java-course — Guion de los personajes: qué hacen y qué dicen en cada evento
// Copyright (c) 2026 David Bueno Vallejo
// Licensed under the MIT License. See LICENSE for details.
// Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
// =============================================================================
//
// Todo lo que dicen y hacen el Profesor Rust y Baby Rust está aquí, en un solo sitio, para que sea fácil añadir
// variaciones: por cada evento y personaje, una lista de animaciones (`clips`, nombres de los GLB) y otra de frases en
// español. `habla` es la probabilidad de que diga algo (1 = siempre, 0 = solo se mueve). El primer clip es el que
// se fotografía para el modo «fijos» (`npm run personajes:fotos`). Al elegir se evitan las últimas que salieron.
//
// Personalidades:
//   · Profesor Rust: robot viejo y oxidado, sabio, de humor seco y cariño de padre. Es JUSTO: exige, pero nunca
//     humilla al alumno; cuando falla, le anima y le dice dónde mirar.
//     Ahora enseña Java, y de eso también sabe lo suyo: «Rust» es el apellido (óxido), no el lenguaje del curso.
//   · Baby Rust: su hijo pequeño, pícaro y un poco malvado. Se ríe de los fallos del alumno, presume de saber más que
//     él (y que su padre) y le pica, siempre en broma y sin insultos de verdad. Cuando acierta, se lo reconoce a
//     regañadientes.
//
// IIFE y script clásico (NATIVE_DESKTOP_APPS.md §3). Expone `window.DBVGuion`.
//
// Personajes heredados del curso de Rust (docs/PERSONAJES.md).

(function () {
  'use strict';

  const GUION = {
    bienvenida: {
      rust: {
        clips: ['greet_01', 'greet_02', 'wave_goodbye_01', 'bow'],
        habla: 1,
        es: [
          'Clanc. Otra vez tú. Bueno, pasa: hoy toca aprender algo, aunque me crujan las articulaciones.',
          'Hola de nuevo. El compilador y yo te estábamos esperando; él, con menos paciencia.',
          'Siéntate. Hoy vamos despacio, que las prisas oxidan más que la lluvia.',
          'Ah, has vuelto. Eso ya es la mitad del trabajo. La otra mitad es leer los errores.',
          'Buenas. Prepárate un café; yo me engraso las bisagras y empezamos.',
          'Aquí estamos otra vez. Si algo no compila hoy, lo arreglamos juntos.',
          'Pasa, pasa. Cada objeto cuida de sus datos; hoy tú cuidas de los míos.',
          'Hola. He pasado la noche ordenando clases y objetos. Cada uno en su fichero.',
          'Adelante. Sin prisa y sin miedo: el compilador regaña, pero no muerde.',
          'Me alegro de verte. Hoy el compilador está de buen humor. Creo.',
        ],
      },
      baby: {
        clips: ['wave_goodbye_01', 'greet_01', 'jump', 'heart_pose'],
        habla: 0.6,
        es: [
          '¡Hala, el humano ha vuelto! A ver cuánto duras hoy.',
          'Papá, ¿otra vez este? Yo ya me sé todo el capítulo.',
          'Hola. Te aviso: hoy voy a contar tus fallos. Llevo una libreta.',
          '¡Bieeen! Alguien que compila peor que yo.',
          'Yo con tu edad ya sabía lo que era un objeto. Bueno, yo soy un objeto.',
          'Hoy te gano. Bueno, te gano todos los días, pero hoy más.',
          'Mi padre dice que sea amable contigo. Lo intentaré. Un poco.',
          '¿Has traído bytes? Los robots pequeños también tenemos hambre.',
        ],
      },
    },

    'reto-correcto': {
      baby: {
        clips: ['cheer', 'clap', 'jump', 'victory_celebration', 'flip'],
        habla: 1,
        es: [
          'Vale, esa la has acertado. Seguro que ha sido suerte.',
          'Hmm. Correcta. Pero yo la habría contestado más rápido.',
          '¡Bien! ¿Me enseñas cómo? No, mejor no, que ya lo sé.',
          'Acertaste. Apúntalo, que no pasa todos los días.',
          'Pse. Hasta un reloj parado acierta dos veces al día.',
          '¡Toma! Bueno, vale, te lo reconozco: bien hecho.',
          'Correcto… Papá, ¿le has soplado tú la respuesta?',
          'Has acertado. No te acostumbres, que la siguiente es más difícil.',
          'Eso ha estado bien. Casi tan bien como lo haría yo.',
          'Grrr. Correcta. Tacho una página de mi libreta de fallos.',
        ],
      },
      rust: {
        clips: ['agree', 'clap', 'standing_relax', 'cheer'],
        habla: 0.4,
        es: [
          'Exacto. Y lo importante es que sabes por qué.',
          'Bien razonado. Así se piensa antes de escribir una línea.',
          'Correcto. El compilador estaría orgulloso, a su manera seca.',
          'Eso es. Ni una tuerca fuera de su sitio.',
          'Bien. Sigue así y pronto me jubilo.',
          'Muy bien. Y no le hagas caso al pequeño: está celoso.',
        ],
      },
    },

    'reto-incorrecto': {
      rust: {
        clips: ['fold_arms', 'scratch', 'look_around', 'wait'],
        habla: 1,
        es: [
          'No pasa nada. Equivocarse aquí es mucho más barato que en producción.',
          'Casi. Vuelve a leer el código despacio, línea a línea, como lo hace Java.',
          'Esa no es. Mira la explicación con calma; los errores enseñan más que los aciertos.',
          'Fallar es parte del oficio. Yo me he oxidado mil veces y aquí sigo.',
          'No es esa, pero vas por buen camino. Pide una pista si la necesitas.',
          'Con calma. Este reto engaña a mucha gente, también a la que ya programa.',
          'Error honesto. Repasa la regla y vuelve a intentarlo; yo te espero.',
          'Mmm, no. Piensa qué hace el programa, no qué te gustaría que hiciera.',
          'Respira. Nadie aprende a programar a la primera, ni siquiera yo.',
          'No le hagas caso al pequeño. Mañana este reto vuelve al repaso y lo bordas.',
        ],
      },
      baby: {
        clips: ['laugh_01', 'laugh_01', 'laugh_01', 'clap', 'freaky', 'dance_03'],
        habla: 1,
        es: [
          '¡Jajaja! ¿Cómo va a ser esa la respuesta?',
          '¡Ja! Qué torpe. Si quieres te enseño yo, que programo Java mejor que tú.',
          'Jijiji… Papá, ¿has visto? ¡Ha fallado!',
          '¿Esa? ¿En serio? Hasta mi padre lo sabía, y eso que está oxidado.',
          'Ay, ay, ay… Apunto uno más en mi libreta de fallos.',
          '¡Jaja! Si el compilador tuviera cara, se estaría riendo. Como yo.',
          'Uy, casi. Bueno, no. Ni casi.',
          '¿Quieres que te lo explique despacito? Muy despacito.',
          '¡Fallo! ¡Fallo! Hoy es mi día favorito.',
          'Tranqui, a mí también me pasaba. Cuando tenía cero días.',
          'Jajaja. Vale, ya paro. No, mentira, no paro.',
          'Yo esa la acerté con los ojos cerrados. Y eso que no tengo párpados.',
          'Mi padre es muy torpe, pero tú… tú le ganas.',
          '¿Eso te lo ha dicho una IA? Porque se nota. Jijiji.',
        ],
      },
    },

    resuelto: {
      rust: {
        clips: ['clap', 'cheer', 'victory_celebration', 'agree'],
        habla: 1,
        es: [
          'Todas las comprobaciones bien. Eso no es suerte: es trabajo.',
          'Resuelto. Guárdate esa sensación; la vas a necesitar en el próximo.',
          'Muy bien. El compilador y las pruebas están de acuerdo, y yo también.',
          'Así se hace. Ahora explícalo en voz alta: si te sale, es tuyo.',
          'Bravo. Hasta me han dejado de crujir las rodillas.',
          'Hecho y bien hecho. Pasemos al siguiente.',
          'Pasan todas las pruebas. Eso es una pequeña victoria.',
          'Excelente. Compara tu solución con la del curso, por curiosidad.',
        ],
      },
      baby: {
        clips: ['jump', 'cheer', 'flip', 'victory_celebration', 'heart_pose'],
        habla: 0.7,
        es: [
          '¡Lo ha resuelto! Bueno, yo lo habría hecho en la mitad de líneas.',
          'Vale, vale, todo bien. No me lo puedo creer.',
          '¡Yuju! Ahora hazlo otra vez sin mirar, a ver.',
          'Papá, ¿le damos una medalla? Una pequeñita.',
          'Resuelto. Te dejo celebrarlo diez segundos. Nueve. Ocho…',
          'No está mal para un humano.',
          '¡Bieeen! ¿Ves como no era tan difícil? Para mí, desde luego, no.',
        ],
      },
    },

    fallo: {
      rust: {
        clips: ['complain_01', 'scratch', 'fold_arms', 'look_around'],
        habla: 1,
        es: [
          'Compila, pero alguna prueba no está de acuerdo. Lee qué esperaba y qué salió.',
          'Las pruebas son tus amigas: te dicen exactamente qué falta.',
          'Casi. Mira la primera ✗; las demás suelen ir detrás.',
          'No pasa nada. Que compile ya es media batalla; ahora, la lógica.',
          'Fíjate en «esperaba» y «salió»: ahí está la diferencia entre lo que hace y lo que debería.',
          'Una prueba que falla no es un fracaso: es una pista con forma de aviso.',
          'Paso a paso. Cambia una cosa, ejecuta y mira qué cambia.',
        ],
      },
      baby: {
        clips: ['laugh_01', 'laugh_01', 'frustrated_01', 'freaky', 'play_mobile_game'],
        habla: 0.8,
        es: [
          '¡Una ✗! ¡Qué letra tan bonita!',
          'Jaja, compila pero no funciona. Clásico.',
          'Las pruebas te están diciendo que no. Yo también te digo que no.',
          '¿Quieres que lo arregle yo? Ah, no, que no me dejan tocar tu código.',
          'Mira, mira, la prueba ha puesto cara de pena.',
          'Uy. Yo de ti leería el mensaje. Yo no lo necesito, claro.',
          'Otro para mi libreta. Ya voy por la página dos.',
        ],
      },
    },

    'error-compilador': {
      rust: {
        clips: ['hit_to_head', 'scratch', 'complain_01', 'afraid'],
        habla: 1,
        es: [
          'El compilador habla claro; léelo despacio, que no es tu enemigo.',
          'Un error de compilación es un regalo: te avisa antes de que el fallo llegue a nadie.',
          'Debajo del editor tienes el error en español. Léelo antes de tocar nada.',
          'Ay, mis tuercas. Tranquilo: el mensaje dice la línea y casi siempre el porqué.',
          'Java no te deja mezclar tipos. Eso, a la larga, te va a encantar.',
          'Lee la primera línea del error. Las demás suelen ser consecuencia.',
          'Esto le pasa a todo el mundo. A mí me pasaba antes de oxidarme.',
          'El compilador es estricto, pero justo. Como yo.',
        ],
      },
      baby: {
        clips: ['laugh_01', 'afraid', 'hit_to_head', 'freaky'],
        habla: 0.8,
        es: [
          '¡Pum! ¡No compila! Jajaja.',
          'El compilador te ha dicho que no. Y él sabe mucho.',
          '¿Has visto cuánto texto rojo? Parece una novela.',
          'Error de compilación. Yo nunca tengo de esos. Bueno, casi nunca.',
          'Huy, huy… mi padre va a tener que engrasarse para explicarte esto.',
          'Shhh, papá, no le digas la respuesta, que es más divertido mirar cómo sufre.',
          '¿Le pido al compilador que te deje intentarlo otra vez? Jiji.',
        ],
      },
    },

    'pista-error': {
      rust: {
        clips: ['agree', 'look_around', 'standing_relax'],
        habla: 1,
        es: [
          'Buena idea mirar la explicación. Así es como se aprende de verdad.',
          'Eso es: leer el error es la mitad de arreglarlo.',
          'Aquí tienes la explicación oficial. Y si el curso lo trata, te digo dónde.',
          'Me encanta que preguntes. Los que preguntan acaban sabiendo.',
          'Léelo con calma. Luego vuelve al código y busca esa misma situación.',
        ],
      },
      baby: {
        clips: ['laugh_01', 'look_around', 'play_mobile_game'],
        habla: 0.7,
        es: [
          '¿Necesitas que te lean el error? Jijiji.',
          'Yo me sé todos los errores de memoria. «Falta un punto y coma»… ¿sigo?',
          'Mira, mira, va a leer las instrucciones. Qué aplicado.',
          'Lee, lee. Yo mientras me echo una partidita.',
          'Ese error es facilísimo. Para mí.',
        ],
      },
    },

    'capitulo-terminado': {
      baby: {
        clips: ['dance_02', 'dance_03', 'dance_04', 'flip', 'victory_celebration'],
        habla: 1,
        es: [
          '¡Capítulo terminado! ¡A bailar!',
          'Has terminado el capítulo. ¡Increíble! Bueno, creíble. Un poco.',
          '¡Fiesta! Pero que conste que yo lo terminé antes.',
          '¡Bieeen! ¿Ves? Tampoco eras tan torpe.',
          'Uno menos. Venga, el siguiente, que me aburro.',
          '¡Papá, baila! Que se lo ha ganado.',
          'Vale, te lo reconozco: hoy me has impresionado. Un poquito.',
        ],
      },
      rust: {
        clips: ['dance_01', 'dance_02', 'dance_04', 'victory_celebration'],
        habla: 0.7,
        es: [
          'Capítulo completo. Me has hecho mover las caderas, y eso ya no es fácil.',
          'Todo resuelto. Esto se celebra, aunque me cruja todo.',
          'Bien hecho. Lo que se aprende en cada capítulo no se oxida.',
          'Terminado. Descansa un poco antes del siguiente: el cerebro también compila.',
          'Enhorabuena. Estoy orgulloso, y no lo digo a menudo.',
        ],
      },
    },

    hito: {
      rust: {
        clips: ['sing_01', 'agree', 'clap'],
        habla: 1,
        es: [
          'Ese reto ya no vuelve al repaso. Lo has aprendido de verdad.',
          'Cuatro veces bien, separadas en el tiempo. Eso ya es memoria de la buena.',
          'Lo que se repasa no se oxida. Bien hecho.',
        ],
      },
      baby: {
        clips: ['heart_pose', 'cheer', 'jump'],
        habla: 0.8,
        es: [
          'Vale, ese ya te lo sabes. Te borro un fallo de mi libreta.',
          '¡Uno menos en el repaso! ¿Y ahora de qué me río yo?',
          'Bueno… esta vez sí que lo sabías.',
        ],
      },
    },
  };

  /** Quién habla primero: el que tiene `habla: 1` y va primero en el guion del evento. */
  const QUIENES = ['rust', 'baby'];

  /**
   * Elige al azar evitando las últimas que salieron (memoria por lista). `aleatorio` se inyecta en los tests.
   * Devuelve el índice elegido.
   */
  function elegir(lista, recientes, aleatorio) {
    const memoria = Math.min(recientes.length, Math.max(0, lista.length - 1), 4);
    const vetados = new Set(recientes.slice(-memoria));
    const libres = lista.map((_, i) => i).filter((i) => !vetados.has(i));
    const i = libres[Math.floor(aleatorio() * libres.length)] ?? 0;
    recientes.push(i);
    if (recientes.length > 8) recientes.shift();
    return i;
  }

  /**
   * Crea un «director» que, para cada evento, decide qué animación hace cada uno y qué dice (si dice algo), sin
   * repetir lo último. Devuelve `[{quien, clip, texto|null}]` en el orden del guion (el que habla primero, primero).
   * @param {object} [o]
   * @param {() => number} [o.aleatorio]
   */
  function director(o = {}) {
    const aleatorio = o.aleatorio ?? Math.random;
    const recientes = new Map();
    const memoria = (clave) => {
      if (!recientes.has(clave)) recientes.set(clave, []);
      return recientes.get(clave);
    };
    function escena(evento, idioma) {
      const g = GUION[evento];
      let salida = null;
      if (g) {
        salida = Object.keys(g).filter((q) => QUIENES.includes(q)).map((quien) => {
          const p = g[quien];
          const clip = p.clips[elegir(p.clips, memoria(`${evento}/${quien}/clip`), aleatorio)];
          const frases = p[idioma] ?? p.es;
          const habla = frases?.length && aleatorio() < p.habla;
          const texto = habla ? frases[elegir(frases, memoria(`${evento}/${quien}/${idioma}`), aleatorio)] : null;
          return { quien, clip, texto };
        });
      }
      return salida;
    }
    return { escena };
  }

  /** El clip «de foto» de cada evento y personaje (el primero de su lista): lo usa el modo «fijos». */
  const pose = (evento, quien) => GUION[evento]?.[quien]?.clips[0] ?? null;

  window.DBVGuion = Object.freeze({ GUION, director, elegir, pose, EVENTOS: Object.freeze(Object.keys(GUION)) });
})();
