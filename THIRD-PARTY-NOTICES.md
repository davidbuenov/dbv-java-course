# Avisos de terceros

Este curso es © 2026 David Bueno Vallejo y se distribuye con licencia MIT (ver [`LICENSE`](./LICENSE)).

El texto, los ejercicios y los diagramas son propios. La aplicación incluye además los programas y recursos que se listan aquí, cada uno con la licencia de su autor.

## 1. Eclipse Temurin (OpenJDK 25)

La aplicación lleva dentro una versión reducida de Java, hecha con `jlink` a partir de [Eclipse Temurin](https://adoptium.net/) 25 y con solo los módulos `java.base` y `jdk.compiler` (más los que estos necesitan). Es quien compila y ejecuta los programas.

- Autoría: Eclipse Adoptium, Oracle y la comunidad OpenJDK.
- Licencia: GNU GPL versión 2 con la excepción Classpath («GPL-2.0 WITH Classpath-exception-2.0»). El texto completo y los avisos de cada componente viajan con la aplicación, en la carpeta `java/legal`.
- Código fuente: <https://github.com/adoptium/temurin-build> y <https://github.com/openjdk/jdk25u>. La versión exacta está en el fichero `java/release` y en [`scripts/preparar-java.mjs`](./scripts/preparar-java.mjs).

Java es una marca registrada de Oracle. Este curso es independiente: ni Oracle ni Eclipse Adoptium lo patrocinan.

## 2. CodeMirror 6 y Lezer (editor de código)

Incluidos en `src/vendor/editor.js`. Sus autores son Marijn Haverbeke y colaboradores; licencia MIT.

```
MIT License

Copyright (C) 2018-2021 by Marijn Haverbeke <marijn@haverbeke.berlin> and others

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in
all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN
THE SOFTWARE.
```

```
MIT License

Copyright (C) 2018 by Marijn Haverbeke <marijn@haverbeke.berlin> and others

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in
all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN
THE SOFTWARE.
```

(El resto de los paquetes `@codemirror/*` y `@lezer/*` incluidos usan el mismo texto de licencia, con el mismo autor.)

## 3. Inter (tipografía de los títulos de la teoría)

- <https://rsms.me/inter/> · © 2016 The Inter Project Authors.
- Licencia SIL Open Font License 1.1. El texto completo está en [`curso/comun/fuentes/Inter-OFL.txt`](./curso/comun/fuentes/Inter-OFL.txt), junto a los ficheros de la fuente.

## 4. three.js (motor 3D de los personajes)

- <https://threejs.org/> · incluido en `src/vendor/personajes.js` (GLTFLoader incluido).

```text
The MIT License

Copyright © 2010-2026 three.js authors

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in
all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN
THE SOFTWARE.
```

## 5. Profesor Rust y Baby Rust (personajes 3D)

- Modelos, esqueleto y animaciones generados por David Bueno Vallejo con [Tripo AI](https://www.tripo3d.ai/) bajo licencia Pro, que le cede el uso de lo generado. Se distribuyen con la licencia MIT del curso. Cómo se regeneran: [`docs/PERSONAJES.md`](./docs/PERSONAJES.md).
