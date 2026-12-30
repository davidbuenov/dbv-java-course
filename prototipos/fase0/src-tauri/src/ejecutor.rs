// =============================================================================
// dbv-java-course — Fase 0: compila y ejecuta varios ficheros con el Java incluido
// Copyright (c) 2026 David Bueno Vallejo
// Licensed under the MIT License. See LICENSE for details.
// Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
// =============================================================================
//
// @spec REQ-08, REQ-09, REQ-11

use std::collections::HashMap;
use std::io::Read;
use std::path::{Path, PathBuf};
use std::process::{Command, Stdio};
use std::thread;
use std::time::{Duration, Instant};

use serde::{Deserialize, Serialize};

const LIMITE_COMPILAR: Duration = Duration::from_secs(30);
const LIMITE_EJECUTAR: Duration = Duration::from_secs(10);
const MAX_SALIDA: u64 = 64 * 1024;
const MAX_FICHEROS: usize = 50;
const MAX_TEXTO: usize = 200 * 1024;

#[derive(Debug, Clone, Deserialize)]
pub struct Fichero {
    pub ruta: String,
    pub texto: String,
}

#[derive(Debug, Clone, Serialize, PartialEq)]
pub struct ErrorJava {
    pub ruta: String,
    pub linea: u32,
    pub columna: u32,
    pub mensaje: String,
}

#[derive(Debug, Clone, Default, Serialize)]
pub struct Resultado {
    pub compila: bool,
    pub salida: String,
    pub errores_texto: String,
    pub errores: Vec<ErrorJava>,
    pub codigo: Option<i32>,
    pub fuera_de_tiempo: bool,
    pub ms_compilar: u128,
    pub ms_ejecutar: u128,
}

struct Proceso {
    codigo: Option<i32>,
    salida: String,
    error: String,
    fuera_de_tiempo: bool,
}

fn es_identificador(nombre: &str) -> bool {
    let mut letras = nombre.chars();
    let inicio = letras.next().is_some_and(|c| c.is_alphabetic() || c == '_' || c == '$');
    inicio && letras.all(|c| c.is_alphanumeric() || c == '_' || c == '$')
}

/// Windows no deja crear ficheros con estos nombres, lleven la extensión que lleven.
fn es_reservado(nombre: &str) -> bool {
    let n = nombre.to_uppercase();
    let numerado = n.len() == 4 && (n.starts_with("COM") || n.starts_with("LPT")) && n.ends_with(|c: char| c.is_ascii_digit());
    numerado || ["CON", "PRN", "AUX", "NUL"].contains(&n.as_str())
}

/// Solo se admite `Clase.java` o `paquete/Clase.java`: así ninguna ruta puede salir de la carpeta temporal (CWE-22).
pub fn validar_ruta(ruta: &str) -> Result<(), String> {
    let Some(sin_extension) = ruta.strip_suffix(".java") else {
        return Err(format!("«{ruta}» tiene que terminar en .java"));
    };
    let malo = sin_extension.split('/').find(|p| !es_identificador(p) || es_reservado(p));
    malo.map_or(Ok(()), |p| Err(format!("«{p}» no vale como nombre en «{ruta}»")))
}

pub fn validar(ficheros: &[Fichero]) -> Result<(), String> {
    if ficheros.is_empty() || ficheros.len() > MAX_FICHEROS {
        return Err(format!("tiene que haber entre 1 y {MAX_FICHEROS} ficheros"));
    }
    let mut vistos: HashMap<String, String> = HashMap::new();
    let mut resultado = Ok(());
    for f in ficheros {
        resultado = resultado.and_then(|()| validar_ruta(&f.ruta));
        if f.texto.len() > MAX_TEXTO {
            resultado = resultado.and(Err(format!("«{}» es demasiado grande", f.ruta)));
        }
        // En Windows y macOS `Hola.java` y `hola.java` son el mismo fichero. Vale igual para las carpetas.
        for (fin, _) in f.ruta.match_indices('/').chain([(f.ruta.len(), "")]) {
            let tramo = &f.ruta[..fin];
            let previo = vistos.insert(tramo.to_lowercase(), tramo.to_string());
            let repetido = previo.is_some_and(|p| p != tramo || fin == f.ruta.len());
            if repetido {
                resultado = resultado.and(Err(format!("«{tramo}» está repetido o solo cambia en las mayúsculas")));
            }
        }
    }
    resultado
}

/// `Paciente.java:5: error: mensaje`, con el código y el `^` que marca la columna en las líneas siguientes.
pub fn leer_errores(texto: &str) -> Vec<ErrorJava> {
    let mut errores: Vec<ErrorJava> = Vec::new();
    for linea in texto.lines() {
        let cabecera = linea.split_once(": error: ").and_then(|(sitio, mensaje)| {
            let (ruta, numero) = sitio.rsplit_once(':')?;
            Some(ErrorJava { ruta: ruta.replace('\\', "/"), linea: numero.parse().ok()?, columna: 1, mensaje: mensaje.to_string() })
        });
        if let Some(nuevo) = cabecera {
            errores.push(nuevo);
        } else if linea.trim() == "^" {
            if let Some(ultimo) = errores.last_mut() {
                ultimo.columna = linea.chars().count() as u32;
            }
        }
    }
    errores
}

fn programa(java: &Path, nombre: &str) -> PathBuf {
    java.join("bin").join(format!("{nombre}{}", std::env::consts::EXE_SUFFIX))
}

/// Sin el entorno del usuario: ni claves ni `JAVA_TOOL_OPTIONS`, `CLASSPATH` o `JAVA_HOME` que cambien el resultado.
fn preparar(java: &Path, nombre: &str, carpeta: &Path) -> Command {
    let mut orden = Command::new(programa(java, nombre));
    orden.env_clear().current_dir(carpeta).stdin(Stdio::null()).stdout(Stdio::piped()).stderr(Stdio::piped());
    // Sin una configuración regional UTF-8, en Linux Java no abre ficheros con tildes en el nombre.
    #[cfg(target_os = "linux")]
    orden.env("LC_ALL", "C.UTF-8");
    #[cfg(windows)]
    {
        use std::os::windows::process::CommandExt;
        const CREATE_NO_WINDOW: u32 = 0x0800_0000;
        orden.creation_flags(CREATE_NO_WINDOW);
        for clave in ["SYSTEMROOT", "TEMP", "TMP"] {
            if let Some(valor) = std::env::var_os(clave) {
                orden.env(clave, valor);
            }
        }
    }
    orden
}

/// Guarda hasta el máximo y descarta el resto, sin dejar de leer: si no, el programa se quedaría bloqueado al escribir.
fn leer<R: Read + Send + 'static>(mut tubo: R) -> thread::JoinHandle<String> {
    thread::spawn(move || {
        let mut datos = Vec::new();
        let _ = tubo.by_ref().take(MAX_SALIDA).read_to_end(&mut datos);
        let _ = std::io::copy(&mut tubo, &mut std::io::sink());
        String::from_utf8_lossy(&datos).into_owned()
    })
}

fn lanzar(mut orden: Command, limite: Duration) -> Result<Proceso, String> {
    let mut hijo = orden.spawn().map_err(|e| format!("no se pudo iniciar {:?}: {e}", orden.get_program()))?;
    let salida = hijo.stdout.take().map(leer);
    let error = hijo.stderr.take().map(leer);
    let inicio = Instant::now();
    let mut fuera_de_tiempo = false;
    let mut estado = hijo.try_wait().map_err(|e| e.to_string())?;
    while estado.is_none() && !fuera_de_tiempo {
        thread::sleep(Duration::from_millis(10));
        estado = hijo.try_wait().map_err(|e| e.to_string())?;
        fuera_de_tiempo = estado.is_none() && inicio.elapsed() >= limite;
    }
    if fuera_de_tiempo {
        let _ = hijo.kill();
        let _ = hijo.wait();
    }
    let texto = |h: Option<thread::JoinHandle<String>>| h.and_then(|h| h.join().ok()).unwrap_or_default();
    Ok(Proceso { codigo: estado.and_then(|e| e.code()), salida: texto(salida), error: texto(error), fuera_de_tiempo })
}

fn escribir(fuentes: &Path, ficheros: &[Fichero]) -> std::io::Result<()> {
    for f in ficheros {
        let destino = fuentes.join(&f.ruta);
        if let Some(carpeta) = destino.parent() {
            std::fs::create_dir_all(carpeta)?;
        }
        std::fs::write(destino, &f.texto)?;
    }
    Ok(())
}

pub fn compilar_y_ejecutar(java: &Path, ficheros: &[Fichero], principal: &str) -> Result<Resultado, String> {
    ejecutar_con_limite(java, ficheros, principal, LIMITE_EJECUTAR)
}

pub fn ejecutar_con_limite(java: &Path, ficheros: &[Fichero], principal: &str, limite: Duration) -> Result<Resultado, String> {
    validar(ficheros)?;
    if !principal.split('.').all(es_identificador) {
        return Err(format!("«{principal}» no vale como clase principal"));
    }
    let temporal = tempfile::Builder::new().prefix("dbv-java-").tempdir().map_err(|e| e.to_string())?;
    let (fuentes, clases) = (temporal.path().join("fuentes"), temporal.path().join("clases"));
    std::fs::create_dir_all(&fuentes).and_then(|()| std::fs::create_dir_all(&clases)).map_err(|e| e.to_string())?;
    escribir(&fuentes, ficheros).map_err(|e| e.to_string())?;

    let mut javac = preparar(java, "javac", &fuentes);
    javac.args(["-J-Dstdout.encoding=UTF-8", "-J-Dstderr.encoding=UTF-8", "-J-Duser.language=en", "-J-XX:TieredStopAtLevel=1"]);
    javac.args(["-encoding", "UTF-8", "-proc:none", "-d"]).arg("../clases").args(ficheros.iter().map(|f| &f.ruta));
    let inicio = Instant::now();
    let compilado = lanzar(javac, LIMITE_COMPILAR)?;
    let mut resultado = Resultado {
        compila: compilado.codigo == Some(0),
        errores: leer_errores(&compilado.error),
        errores_texto: compilado.error,
        codigo: compilado.codigo,
        fuera_de_tiempo: compilado.fuera_de_tiempo,
        ms_compilar: inicio.elapsed().as_millis(),
        ..Default::default()
    };
    if resultado.compila {
        let mut orden = preparar(java, "java", &fuentes);
        orden.args(["-Dstdout.encoding=UTF-8", "-Dstderr.encoding=UTF-8", "-Xmx256m", "-cp", "../clases", principal]);
        let inicio = Instant::now();
        let hecho = lanzar(orden, limite)?;
        resultado.salida = hecho.salida;
        resultado.errores_texto = hecho.error;
        resultado.codigo = hecho.codigo;
        resultado.fuera_de_tiempo = hecho.fuera_de_tiempo;
        resultado.ms_ejecutar = inicio.elapsed().as_millis();
    }
    Ok(resultado)
}

#[cfg(test)]
#[path = "ejecutor_tests.rs"]
mod tests;
