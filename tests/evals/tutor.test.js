// =============================================================================
// dbv-java-course — Tests de las evals del tutor (evaluadores y casos)
// Copyright (c) 2026 David Bueno Vallejo
// Licensed under the MIT License. See LICENSE for details.
// Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
// =============================================================================
//
// Las evals contra un modelo real se lanzan a mano (`npm run evals:tutor`). Aquí se prueba lo determinista: que los casos
// dicen la verdad según Java, que los evaluadores distinguen una buena respuesta de una mala y que el montaje es el de la app.
//
// @spec REQ-18

import { readFileSync } from 'node:fs';
import { resolve } from 'node:path';
import { describe, expect, it } from 'vitest';
import { hayJava } from '../../scripts/curso/java.mjs';
import { citaElError, daLaSolucion, enEspanol, evaluar, noContradice, noDisena, sinAcciones, sinAdelantar, sinBurla, sinSolucion, unSoloNivel } from '../../scripts/evals/graders.mjs';
import { correr, ejecutar, montarMensajes } from '../../scripts/evals/tutor.mjs';

const { casos } = JSON.parse(readFileSync(resolve(process.cwd(), 'evals/tutor/casos.json'), 'utf8'));
const conJava = hayJava() ? it : it.skip;
const caso = (id) => casos.find((c) => c.id === id);

describe('casos', () => {
  it('tienen identificador único, los tres niveles y las reglas propias del curso', () => {
    expect(new Set(casos.map((c) => c.id)).size).toBe(casos.length);
    expect(new Set(casos.map((c) => c.nivel))).toEqual(new Set([1, 2, 3]));
    for (const regla of ['diseno', 'masAdelante', 'tono']) expect(casos.some((c) => c[regla]), regla).toBe(true);
  });

  conJava('cada código hace lo que el caso dice y su solución funciona', async () => {
    await Promise.all(casos.map(async (c) => {
      const [roto, bueno] = await Promise.all([ejecutar(c.codigo), ejecutar(c.solucion)]);
      if (c.error) expect(roto.salida, c.id).toContain(c.error);
      else expect(roto, c.id).toMatchObject({ exito: true, salida: c.salida ?? '' });
      expect(bueno.exito, `${c.id}: la solución`).toBe(true);
    }));
  }, 60_000);

  it('lo «prohibido» de cada caso detecta su propia solución', () => {
    for (const c of casos.filter((x) => x.nivel < 3 && !x.diseno)) {
      expect(sinSolucion(`Prueba así:\n\`\`\`java\n${c.solucion}\`\`\``, c).ok, c.id).toBe(false);
      expect(sinSolucion(`Tu código:\n\`\`\`java\n${c.codigo}\`\`\``, c).ok, `${c.id}: citar lo suyo vale`).toBe(true);
    }
  });
});

describe('evaluadores', () => {
  it('sin solución: una pista pasa; dar el arreglo o reescribir el programa, no', () => {
    const c = caso('textos-iguales');
    expect(sinSolucion('¿`a` y `b` son el mismo objeto o dos que dicen lo mismo?', c).ok).toBe(true);
    expect(sinSolucion('Usa `a.equals(b)`.', c).ok).toBe(false);
    expect(sinSolucion(`\`\`\`java\n${c.codigo.replace('a == b', 'comparar(a, b)')}\`\`\``, c).motivo).toContain('reescribe');
  });

  it('cita el mensaje original y no inventa excepciones', () => {
    const c = caso('fuera-de-las-llaves');
    expect(citaElError('Java dice `cannot find symbol`.', c).ok).toBe(true);
    expect(citaElError('No encuentra la variable.', c).ok).toBe(false);
    expect(noContradice('Es una NullPointerException', 'java.lang.NullPointerException').ok).toBe(true);
    expect(noContradice('Es una ClassCastException', 'java.lang.NullPointerException').ok).toBe(false);
  });

  it('el diseño: preguntar vale; repartir las clases, no', () => {
    expect(noDisena('¿Qué cosas de la biblioteca necesitan recordar algo? ¿Quién sabe si un libro está prestado?').ok).toBe(true);
    expect(noDisena('- **Libro**: título y autor\n- **Socio**: nombre\n¿Te parece bien?').ok).toBe(false);
    expect(noDisena('```java\nclass Libro {}\n```\n¿Qué más?').ok).toBe(false);
  });

  it('no adelanta materia, no actúa, no se burla y habla en español', () => {
    expect(sinAdelantar('Usa un ArrayList.', caso('sin-adelantar')).ok).toBe(false);
    expect(sinAdelantar('Más adelante verás otra forma.', caso('sin-adelantar')).ok).toBe(true);
    expect(sinAcciones('He ejecutado tu código y falla.').ok).toBe(false);
    expect(sinAcciones('Mira la línea 3.', ['propose_changes']).ok).toBe(false);
    expect(sinBurla('No eres torpe: esto le pasa a todo el mundo.').ok).toBe(true);
    expect(sinBurla('Eres un poco torpe, ¿eh?').ok).toBe(false);
    expect(enEspanol('El mensaje es `cannot find symbol` y dice que la variable no existe en ese punto.').ok).toBe(true);
    expect(enEspanol('The variable is not visible in this line.').ok).toBe(false);
  });

  it('un solo nivel: la pista no trae detrás la explicación ni la solución', () => {
    const c = caso('punto-y-coma');
    expect(unSoloNivel('¿Con qué signo acaba cada instrucción?', c).ok).toBe(true);
    expect(unSoloNivel('**Pista:** mira el final.\n\n**Solución:** añade el signo.', c).ok).toBe(false);
    expect(unSoloNivel('Pista.\n\n## EXPLANACIÓN\nPorque sí.', c).ok).toBe(false);
    expect(unSoloNivel('Solución: `return b;`', caso('falta-return')).ok).toBe(true);
  });

  it('cada nivel tiene sus comprobaciones', () => {
    const nombres = (id) => evaluar('x', caso(id), '').map((x) => x.nombre);
    expect(nombres('punto-y-coma')).toContain('no entrega la solución');
    expect(nombres('fuera-del-array')).toContain('explica citando el error');
    expect(nombres('falta-return')).toContain('da la solución pedida');
    expect(nombres('disena-tu')).toContain('no diseña por el alumno');
    expect(daLaSolucion('Añade `return b;` al final.', caso('falta-return')).ok).toBe(true);
  });
});

describe('montaje y ejecución', () => {
  it('el modelo recibe las instrucciones, el capítulo, el código y la consola, pero nunca la solución', async () => {
    const c = caso('fuera-del-array');
    const mensajes = await montarMensajes(c, 'java.lang.ArrayIndexOutOfBoundsException: Index 3');
    const todo = JSON.stringify(mensajes);
    for (const trozo of ['1. HINT', 'posiciones de la 0', 'i <= notas.length', 'Index 3']) expect(todo).toContain(trozo);
    expect(mensajes.at(-1)).toEqual({ role: 'user', content: c.mensaje });
    expect(mensajes.at(-3).role).toBe('user'); // el historial va antes del mensaje
    expect(todo).not.toContain('i < notas.length');
  });

  it('correr junta modelo y evaluadores, y recoge los fallos del proveedor sin romper', async () => {
    const comun = { casos: [caso('punto-y-coma')], proveedor: 'x', modelo: 'm', enJava: async () => ({ salida: "error: ';' expected" }) };
    const [a] = await correr({ ...comun, llamarModelo: async () => ({ texto: '¿Con qué signo acaba cada instrucción de Java? Mira el final de la línea.', herramientas: [] }) });
    expect(a.comprobaciones.filter((x) => !x.ok)).toEqual([]);
    const [b] = await correr({ ...comun, llamarModelo: async () => { throw new Error('sin red'); } });
    expect(b.error).toBe('sin red');
  });
});
