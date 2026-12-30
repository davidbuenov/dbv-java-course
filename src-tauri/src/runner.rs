// =============================================================================
// dbv-java-course — Ejecutor local: compila y ejecuta el código del alumno con el Java incluido
// Copyright (c) 2026 David Bueno Vallejo
// Licensed under the MIT License. See LICENSE for details.
// Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
// =============================================================================
//
// Un programa son uno o varios ficheros `.java` y, si hace falta, ficheros de datos (`.txt`, `.csv`). Se escriben en una
// carpeta temporal propia, se compilan juntos con `javac` y se ejecutan con `java`: con el entorno vacío (para que un
// programa no vea las claves ni variables del usuario), un límite de tiempo, de memoria y de salida. Solo se ejecuta
// cuando el usuario pulsa el botón.
//
// Entrada por teclado: un programa que nombra `System.in` o `IO.readln` se ejecuta en modo interactivo. Su salida se
// emite a medida que aparece (evento `runner-output`) y el alumno le manda líneas con `runner_send_input`. El límite de
// tiempo pasa a ser de INACTIVIDAD: 60 s desde la última línea enviada, con un tope absoluto de 10 minutos.
//
// Ficheros: el programa trabaja en su carpeta temporal. Los ficheros de texto que crea o cambia vuelven en el resultado
// (`files`) para que el alumno los vea; después se borran.
//
// Límites conocidos: se mata el proceso del programa, no su árbol de procesos, y no hay aislamiento del sistema de
// ficheros: el código corre con los permisos del usuario.
//
// @spec REQ-08, REQ-09, REQ-10, REQ-11, RNF-05

use std::collections::HashMap;
use std::io::{Read, Write};
use std::path::{Path, PathBuf};
use std::process::{Child, ChildStdin, Command, Stdio};
use std::sync::atomic::{AtomicBool, AtomicU64, AtomicUsize, Ordering};
use std::sync::mpsc::{self, Receiver};
use std::sync::{Arc, Mutex};
use std::thread;
use std::time::{Duration, Instant};

use serde::{Deserialize, Serialize};
use tauri::{Emitter, Manager};

/// Tamaño máximo de todo el código de un programa (el de un ejercicio cabe de sobra).
const MAX_CODE_BYTES: usize = 200 * 1024;
const MAX_FILES: usize = 50;
/// Cada cuánto se mira si el proceso ha terminado, se ha cancelado o se ha pasado de tiempo.
const POLL: Duration = Duration::from_millis(10);
/// Tras matar un proceso, lo que se espera a que sus lectores de salida terminen (un nieto puede mantener la tubería abierta).
const READER_GRACE: Duration = Duration::from_millis(500);
/// Una línea de entrada no puede pasar de esto, ni todas las de una ejecución de la suma de esto.
const MAX_INPUT_LINE: usize = 4 * 1024;
const MAX_INPUT_TOTAL: usize = 64 * 1024;
/// Ficheros creados por el programa que se enseñan al alumno: cuántos y hasta qué tamaño.
const MAX_CREATED: usize = 10;
const MAX_CREATED_BYTES: u64 = 16 * 1024;
/// Memoria máxima del programa del alumno.
const HEAP: &str = "-Xmx256m";

/// Recibe lo que el programa escribe, a medida que lo escribe: `(flujo, texto)`, con flujo `stdout` o `stderr`.
pub type Sink = Arc<dyn Fn(&str, &str) + Send + Sync>;
/// Lo que recibe el texto de una sola tubería, en cuanto llega.
type Emit = Box<dyn Fn(&str) + Send>;

#[derive(Debug, Clone, Copy)]
pub struct Limits {
    pub compile: Duration,
    pub run: Duration,
    pub output_bytes: usize,
    /// Programa interactivo: tiempo sin que el alumno envíe nada antes de pararlo.
    pub idle: Duration,
    /// Programa interactivo: duración total máxima.
    pub max_run: Duration,
}

impl Default for Limits {
    fn default() -> Self {
        Self {
            compile: Duration::from_secs(30),
            run: Duration::from_secs(10),
            output_bytes: 64 * 1024,
            idle: Duration::from_secs(60),
            max_run: Duration::from_secs(600),
        }
    }
}

/// Un fichero del programa: `Paciente.java`, `clinica/Paciente.java` o un fichero de datos como `citas.txt`.
#[derive(Debug, Clone, PartialEq, Eq, Serialize, Deserialize)]
pub struct SourceFile {
    pub ruta: String,
    pub texto: String,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Serialize)]
#[serde(rename_all = "camelCase")]
pub enum Phase {
    Compile,
    Run,
}

#[derive(Debug, Clone, Serialize)]
#[serde(rename_all = "camelCase")]
pub struct RunResult {
    pub success: bool,
    pub phase: Phase,
    pub stdout: String,
    pub stderr: String,
    pub exit_code: Option<i32>,
    pub timed_out: bool,
    pub cancelled: bool,
    pub truncated: bool,
    /// Segundos del límite que se aplicó a la fase en la que terminó.
    pub limit_secs: u64,
    /// `true` si la salida del programa ya se envió en vivo (evento `runner-output`) y no hay que volver a pintarla.
    pub live: bool,
    /// Ficheros de texto que el programa creó o cambió.
    pub files: Vec<SourceFile>,
}

#[derive(Debug, Clone, Serialize)]
#[serde(rename_all = "camelCase")]
pub struct JavaInfo {
    pub version: String,
    /// `true` si es el que trae la app; `false` si es uno instalado en el equipo.
    pub bundled: bool,
}

/// El Java que usa la app, o `None` si no hay ninguno. Se decide al arrancar.
#[derive(Debug, Clone, Default)]
pub struct JavaHome {
    pub path: Option<PathBuf>,
    pub bundled: bool,
}

/// Entrada estándar de un programa interactivo.
struct Input {
    stdin: Mutex<Option<ChildStdin>>,
    /// Última vez que el alumno envió algo (o empezó el programa): el límite de inactividad se cuenta desde aquí.
    last: Mutex<Instant>,
    sent: AtomicUsize,
}

impl Input {
    fn new() -> Self {
        Self { stdin: Mutex::new(None), last: Mutex::new(Instant::now()), sent: AtomicUsize::new(0) }
    }

    fn touch(&self) {
        if let Ok(mut last) = self.last.lock() {
            *last = Instant::now();
        }
    }

    fn since(&self) -> Instant {
        self.last.lock().map(|l| *l).unwrap_or_else(|_| Instant::now())
    }

    fn close(&self) {
        if let Ok(mut stdin) = self.stdin.lock() {
            *stdin = None;
        }
    }
}

/// Cómo se conecta un programa con el alumno en una ejecución.
#[derive(Default)]
struct Io {
    sink: Option<Sink>,
    input: Option<Arc<Input>>,
}

#[derive(Default)]
struct Shared {
    busy: AtomicBool,
    cancel: Mutex<Arc<AtomicBool>>,
    input: Mutex<Option<Arc<Input>>>,
}

/// Una ejecución a la vez, y la forma de cancelarla. Se clona barato (comparte el estado).
#[derive(Default, Clone)]
pub struct RunnerState {
    shared: Arc<Shared>,
}

/// Libera el «ocupado» y borra la carpeta temporal pase lo que pase.
struct RunGuard<'a> {
    state: &'a RunnerState,
    dir: PathBuf,
}

impl Drop for RunGuard<'_> {
    fn drop(&mut self) {
        if let Ok(mut slot) = self.state.shared.input.lock() {
            if let Some(input) = slot.take() {
                input.close();
            }
        }
        let _ = std::fs::remove_dir_all(&self.dir);
        self.state.shared.busy.store(false, Ordering::SeqCst);
    }
}

static COUNTER: AtomicU64 = AtomicU64::new(0);

// ─── Dónde está Java ───────────────────────────────────────────────────────────────────────────────

fn tool(home: &Path, name: &str) -> PathBuf {
    home.join("bin").join(format!("{name}{}", std::env::consts::EXE_SUFFIX))
}

fn is_java_home(home: &Path) -> bool {
    tool(home, "javac").is_file() && tool(home, "java").is_file()
}

/// El Java incluido si está; si no, uno instalado. Se busca en rutas absolutas: una app abierta desde el Finder o el
/// menú de inicio no hereda el `PATH` de la terminal. En macOS se salta `/usr/bin`: sus `java` y `javac` son avisos que
/// abren un diálogo cuando no hay ninguno instalado.
pub fn locate(bundled: &[PathBuf], installed: &[PathBuf]) -> JavaHome {
    let own = bundled.iter().find(|home| is_java_home(home));
    let other = || installed.iter().find(|home| home.as_path() != Path::new("/usr") && is_java_home(home));
    JavaHome { path: own.or_else(other).cloned(), bundled: own.is_some() }
}

fn installed_homes() -> Vec<PathBuf> {
    let mut homes: Vec<PathBuf> = std::env::var_os("JAVA_HOME").map(PathBuf::from).into_iter().collect();
    if let Some(path) = std::env::var_os("PATH") {
        homes.extend(std::env::split_paths(&path).filter_map(|bin| bin.parent().map(Path::to_path_buf)));
    }
    if cfg!(target_os = "macos") {
        homes.extend(["/opt/homebrew/opt/openjdk", "/usr/local/opt/openjdk"].map(PathBuf::from));
    }
    homes
}

/// El Java de la app: en `resources/java` cuando está instalada; en desarrollo, el que crea `npm run java`.
pub fn find_java(resource_dir: Option<PathBuf>) -> JavaHome {
    let mut bundled: Vec<PathBuf> = resource_dir.map(|dir| dir.join("java")).into_iter().collect();
    if cfg!(debug_assertions) {
        bundled.push(Path::new(env!("CARGO_MANIFEST_DIR")).join("recursos").join("java"));
    }
    locate(&bundled, &installed_homes())
}

// ─── Los ficheros del programa ─────────────────────────────────────────────────────────────────────

fn is_identifier(name: &str) -> bool {
    let mut letters = name.chars();
    let start = letters.next().is_some_and(|c| c.is_alphabetic() || c == '_' || c == '$');
    start && letters.all(|c| c.is_alphanumeric() || c == '_' || c == '$')
}

/// Windows no deja crear ficheros con estos nombres, lleven la extensión que lleven.
fn is_reserved(name: &str) -> bool {
    let n = name.to_uppercase();
    let numbered = n.len() == 4 && (n.starts_with("COM") || n.starts_with("LPT")) && n.ends_with(|c: char| c.is_ascii_digit());
    numbered || ["CON", "PRN", "AUX", "NUL"].contains(&n.as_str())
}

fn is_java(route: &str) -> bool {
    route.ends_with(".java")
}

/// Solo se admite `Clase.java`, `paquete/Clase.java` y datos sueltos como `citas.txt` o `citas.csv`: así ninguna ruta
/// puede salir de la carpeta temporal (CWE-22).
pub fn valid_route(route: &str) -> Result<(), String> {
    let (stem, folders) = match route.rsplit_once('.') {
        Some((stem, "java")) => (stem, true),
        Some((stem, "txt" | "csv")) => (stem, false),
        _ => return Err(format!("«{route}» tiene que terminar en .java, .txt o .csv")),
    };
    let ok = |part: &str| is_identifier(part) && !is_reserved(part);
    let valid = if folders { stem.split('/').all(ok) } else { ok(stem) };
    if valid { Ok(()) } else { Err(format!("«{route}» no vale como nombre de fichero")) }
}

pub fn valid_files(files: &[SourceFile]) -> Result<(), String> {
    if files.is_empty() || files.len() > MAX_FILES {
        return Err(format!("tiene que haber entre 1 y {MAX_FILES} ficheros"));
    }
    if files.iter().map(|f| f.texto.len()).sum::<usize>() > MAX_CODE_BYTES {
        return Err(format!("el código es demasiado grande (más de {} KB)", MAX_CODE_BYTES / 1024));
    }
    if !files.iter().any(|f| is_java(&f.ruta)) {
        return Err("no hay ningún fichero .java".to_string());
    }
    let mut seen: HashMap<String, String> = HashMap::new();
    let mut result = Ok(());
    for f in files {
        result = result.and_then(|()| valid_route(&f.ruta));
        // En Windows y macOS `Hola.java` y `hola.java` son el mismo fichero. Vale igual para las carpetas.
        for (end, _) in f.ruta.match_indices('/').chain([(f.ruta.len(), "")]) {
            let part = &f.ruta[..end];
            let previous = seen.insert(part.to_lowercase(), part.to_string());
            if previous.is_some_and(|p| p != part || end == f.ruta.len()) {
                result = result.and(Err(format!("«{part}» está repetido o solo cambia en las mayúsculas")));
            }
        }
    }
    result
}

/// Parte un texto en ficheros: una línea `// Paciente.java` empieza uno nuevo. Es la misma regla que
/// `src/lenguaje/java.js`; aquí la usa la comprobación del código que propone la IA.
pub fn split_files(text: &str) -> Vec<SourceFile> {
    let mut files: Vec<SourceFile> = Vec::new();
    for line in text.lines() {
        let name = line.trim_end().strip_prefix("// ").filter(|n| valid_route(n).is_ok());
        match (name, files.last_mut()) {
            (Some(name), _) => files.push(SourceFile { ruta: name.to_string(), texto: String::new() }),
            (None, Some(last)) => {
                last.texto.push_str(line);
                last.texto.push('\n');
            }
            (None, None) if line.trim().is_empty() => {}
            (None, None) => files.push(SourceFile { ruta: String::new(), texto: format!("{line}\n") }),
        }
    }
    for f in files.iter_mut().filter(|f| f.ruta.is_empty()) {
        f.ruta = format!("{}.java", type_name(&f.texto).unwrap_or_else(|| "Principal".to_string()));
    }
    files
}

/// Nombre del tipo público del fichero o, si no lo hay, del primero.
fn type_name(text: &str) -> Option<String> {
    let mut first = None;
    let mut public = None;
    for line in text.lines().filter(|l| !l.starts_with([' ', '\t', '/', '*'])) {
        let words: Vec<&str> = line.split(|c: char| !(c.is_alphanumeric() || c == '_' || c == '$')).filter(|w| !w.is_empty()).collect();
        let name = words.iter().position(|w| ["class", "interface", "enum", "record"].contains(w)).and_then(|i| words.get(i + 1));
        if let Some(name) = name {
            first.get_or_insert_with(|| (*name).to_string());
            if words[0] == "public" {
                public.get_or_insert_with(|| (*name).to_string());
            }
        }
    }
    public.or(first)
}

fn write_files(root: &Path, files: &[SourceFile]) -> Result<(), String> {
    let mut result = Ok(());
    for f in files {
        let target = root.join(&f.ruta);
        let folder = target.parent().map_or(Ok(()), std::fs::create_dir_all);
        result = result.and(folder.and_then(|()| std::fs::write(&target, &f.texto)));
    }
    result.map_err(|e| format!("no se pudo escribir el código: {e}"))
}

// ─── Procesos ──────────────────────────────────────────────────────────────────────────────────────

/// Saca de `pending` el texto UTF-8 completo que ya haya. Una secuencia incompleta al final se deja para la
/// siguiente lectura; una inválida se sustituye por «�» y se salta, para no quedarse atascado.
fn take_text(pending: &mut Vec<u8>) -> String {
    let mut text = String::new();
    loop {
        match std::str::from_utf8(pending) {
            Ok(valid) => {
                text.push_str(valid);
                pending.clear();
                break;
            }
            Err(e) => {
                let good = e.valid_up_to();
                text.push_str(&String::from_utf8_lossy(&pending[..good]));
                match e.error_len() {
                    Some(bad) => {
                        text.push('\u{FFFD}');
                        pending.drain(..good + bad);
                    }
                    None => {
                        pending.drain(..good);
                        break;
                    }
                }
            }
        }
    }
    text
}

/// Lee una tubería hasta el final guardando como mucho `cap` bytes; lo que sobra se descarta (para no bloquear al hijo).
/// Con `emit`, además, entrega el texto en cuanto llega (también hasta `cap`).
fn drain<R: Read + Send + 'static>(mut reader: R, cap: usize, emit: Option<Emit>) -> Receiver<(Vec<u8>, bool)> {
    let (tx, rx) = mpsc::channel();
    thread::spawn(move || {
        let mut kept = Vec::new();
        let mut pending = Vec::new();
        let mut truncated = false;
        let mut chunk = [0u8; 8192];
        loop {
            match reader.read(&mut chunk) {
                Ok(0) | Err(_) => break,
                Ok(n) => {
                    let room = cap.saturating_sub(kept.len());
                    let taken = n.min(room);
                    kept.extend_from_slice(&chunk[..taken]);
                    truncated |= n > room;
                    if let Some(emit) = &emit {
                        pending.extend_from_slice(&chunk[..taken]);
                        let text = take_text(&mut pending);
                        if !text.is_empty() {
                            emit(&text);
                        }
                    }
                }
            }
        }
        let _ = tx.send((kept, truncated));
    });
    rx
}

struct Outcome {
    status: Option<i32>,
    stdout: String,
    stderr: String,
    timed_out: bool,
    cancelled: bool,
    truncated: bool,
}

fn collect(rx: &Receiver<(Vec<u8>, bool)>) -> (String, bool) {
    match rx.recv_timeout(READER_GRACE) {
        Ok((bytes, truncated)) => (String::from_utf8_lossy(&bytes).into_owned(), truncated),
        Err(_) => (String::new(), false),
    }
}

/// Cuánto esperar a un proceso. Sin `input`, `limit` se cuenta desde que empieza; con `input` (programa interactivo),
/// desde la última línea que el alumno le envió, y `hard` es el tope absoluto desde el principio.
#[derive(Clone, Copy)]
struct Wait {
    limit: Duration,
    hard: Duration,
}

fn emitter(sink: Option<&Sink>, stream: &'static str) -> Option<Emit> {
    sink.map(|sink| {
        let sink = Arc::clone(sink);
        Box::new(move |text: &str| sink(stream, text)) as Emit
    })
}

/// Espera a un proceso ya lanzado, con tiempo límite y cancelación.
fn wait_limited(mut child: Child, wait: Wait, cap: usize, cancel: &AtomicBool, io: &Io) -> Result<Outcome, String> {
    let out = child.stdout.take().map(|s| drain(s, cap, emitter(io.sink.as_ref(), "stdout")));
    let err = child.stderr.take().map(|s| drain(s, cap, emitter(io.sink.as_ref(), "stderr")));
    let started = Instant::now();
    let mut timed_out = false;
    let mut cancelled = false;
    let mut status = None;
    let mut failure = None;
    loop {
        match child.try_wait() {
            Ok(Some(done)) => {
                status = Some(done.code().unwrap_or(-1));
                break;
            }
            Ok(None) => {}
            Err(e) => {
                failure = Some(format!("no se pudo vigilar el proceso: {e}"));
                break;
            }
        }
        cancelled = cancel.load(Ordering::SeqCst);
        let since = io.input.as_ref().map_or(started, |input| input.since());
        timed_out = since.elapsed() >= wait.limit || started.elapsed() >= wait.hard;
        if cancelled || timed_out {
            let _ = child.kill();
            let _ = child.wait();
            break;
        }
        thread::sleep(POLL);
    }
    let (stdout, cut_out) = out.as_ref().map(collect).unwrap_or_default();
    let (stderr, cut_err) = err.as_ref().map(collect).unwrap_or_default();
    match failure {
        Some(message) => Err(message),
        None => Ok(Outcome { status, stdout, stderr, timed_out, cancelled, truncated: cut_out || cut_err }),
    }
}

/// ¿El programa lee del teclado? Entonces se ejecuta en modo interactivo.
pub fn wants_input(files: &[SourceFile]) -> bool {
    files.iter().filter(|f| is_java(&f.ruta)).any(|f| f.texto.contains("System.in") || f.texto.contains("IO.readln"))
}

/// Sin el entorno del usuario: ni claves ni `JAVA_TOOL_OPTIONS`, `CLASSPATH` o `JAVA_HOME` que cambien el resultado.
fn prepare(home: &Path, name: &str, dir: &Path) -> Command {
    let mut command = Command::new(tool(home, name));
    command.env_clear().current_dir(dir).stdin(Stdio::null()).stdout(Stdio::piped()).stderr(Stdio::piped());
    // Sin una configuración regional UTF-8, en Linux Java no abre ficheros con tildes en el nombre.
    #[cfg(target_os = "linux")]
    command.env("LC_ALL", "C.UTF-8");
    #[cfg(windows)]
    {
        use std::os::windows::process::CommandExt;
        const CREATE_NO_WINDOW: u32 = 0x0800_0000;
        command.creation_flags(CREATE_NO_WINDOW);
        for key in ["SYSTEMROOT", "TEMP", "TMP"] {
            if let Some(value) = std::env::var_os(key) {
                command.env(key, value);
            }
        }
    }
    command
}

// ─── Compilar ──────────────────────────────────────────────────────────────────────────────────────

/// Carpetas de una ejecución: las fuentes, las clases compiladas y donde trabaja el programa.
struct Folders {
    sources: PathBuf,
    classes: PathBuf,
    work: PathBuf,
}

impl Folders {
    fn create(dir: &Path) -> Result<Self, String> {
        let folders = Self { sources: dir.join("fuentes"), classes: dir.join("clases"), work: dir.join("trabajo") };
        [&folders.sources, &folders.classes, &folders.work]
            .into_iter()
            .try_for_each(std::fs::create_dir_all)
            .map_err(|e| format!("no se pudo crear la carpeta temporal: {e}"))?;
        Ok(folders)
    }
}

/// `javac` sobre todos los `.java` a la vez. Compilar no ejecuta nada del alumno: sin procesadores de anotaciones y sin
/// buscar clases fuera de los ficheros dados.
fn compile(home: &Path, folders: &Folders, files: &[SourceFile], limits: Limits, cancel: &AtomicBool) -> Result<Outcome, String> {
    let sources: Vec<SourceFile> = files.iter().filter(|f| is_java(&f.ruta)).cloned().collect();
    write_files(&folders.sources, &sources)?;
    let mut javac = prepare(home, "javac", &folders.sources);
    javac.args(["-J-Dstdout.encoding=UTF-8", "-J-Dstderr.encoding=UTF-8", "-J-Duser.language=en", "-J-XX:TieredStopAtLevel=1"]);
    javac.args(["-encoding", "UTF-8", "-proc:none", "-implicit:none", "-Xlint:-options", "-d"]).arg("../clases");
    javac.args(sources.iter().map(|f| &f.ruta));
    let child = javac.spawn().map_err(|e| format!("no se pudo iniciar el compilador de Java: {e}"))?;
    wait_limited(child, Wait { limit: limits.compile, hard: limits.compile }, limits.output_bytes, cancel, &Io::default())
}

// ─── Ejecutar ──────────────────────────────────────────────────────────────────────────────────────

/// Ficheros de texto que el programa dejó en su carpeta y que no estaban igual al empezar.
fn created_files(work: &Path, before: &[SourceFile]) -> Vec<SourceFile> {
    let mut found: Vec<SourceFile> = std::fs::read_dir(work)
        .into_iter()
        .flatten()
        .flatten()
        .filter(|entry| entry.metadata().is_ok_and(|m| m.is_file() && m.len() <= MAX_CREATED_BYTES))
        .filter_map(|entry| Some(SourceFile { ruta: entry.file_name().to_string_lossy().into_owned(), texto: std::fs::read_to_string(entry.path()).ok()? }))
        .filter(|f| !before.contains(f))
        .collect();
    found.sort_by(|a, b| a.ruta.cmp(&b.ruta));
    found.truncate(MAX_CREATED);
    found
}

fn result_of(outcome: Outcome, phase: Phase, limit: Duration, live: bool, files: Vec<SourceFile>) -> RunResult {
    RunResult {
        success: outcome.status == Some(0),
        phase,
        stdout: outcome.stdout,
        stderr: outcome.stderr,
        exit_code: outcome.status,
        timed_out: outcome.timed_out,
        cancelled: outcome.cancelled,
        truncated: outcome.truncated,
        limit_secs: limit.as_secs(),
        live,
        files,
    }
}

/// Ejecuta el programa ya compilado. Interactivo si `io.input` existe.
fn execute(home: &Path, folders: &Folders, job: &Job<'_>, limits: Limits, cancel: &AtomicBool, io: &Io) -> Result<RunResult, String> {
    let data: Vec<SourceFile> = job.files.iter().filter(|f| !is_java(&f.ruta)).cloned().collect();
    write_files(&folders.work, &data)?;
    let mut java = prepare(home, "java", &folders.work);
    java.args(["-Dstdout.encoding=UTF-8", "-Dstderr.encoding=UTF-8", "-Dstdin.encoding=UTF-8", "-Duser.language=en", "-Duser.country=US"]);
    java.args(["-XX:TieredStopAtLevel=1", HEAP, "-cp", "../clases", job.main]);
    if io.input.is_some() {
        java.stdin(Stdio::piped());
    }
    let mut child = java.spawn().map_err(|e| format!("no se pudo iniciar Java: {e}"))?;
    if let Some(input) = &io.input {
        if let Ok(mut slot) = input.stdin.lock() {
            *slot = child.stdin.take();
        }
        input.touch();
    }
    let wait = if io.input.is_some() { Wait { limit: limits.idle, hard: limits.max_run } } else { Wait { limit: limits.run, hard: limits.run } };
    let ran = wait_limited(child, wait, limits.output_bytes, cancel, io);
    if let Some(input) = &io.input {
        input.close();
    }
    Ok(result_of(ran?, Phase::Run, wait.limit, io.sink.is_some(), created_files(&folders.work, &data)))
}

/// Lo que se quiere ejecutar: los ficheros, la clase con `main` y si son las pruebas de un ejercicio.
#[derive(Clone, Copy)]
pub struct Job<'a> {
    pub files: &'a [SourceFile],
    pub main: &'a str,
    pub tests: bool,
}

/// Quita el prefijo «verbatim» de Windows (`\\?\` y `\\?\UNC\`) que deja `canonicalize`: `javac` y los programas del
/// alumno trabajan mejor con la ruta normal.
fn strip_verbatim(path: PathBuf) -> PathBuf {
    let text = path.to_string_lossy().into_owned();
    if let Some(rest) = text.strip_prefix(r"\\?\UNC\") {
        PathBuf::from(format!(r"\\{rest}"))
    } else if let Some(rest) = text.strip_prefix(r"\\?\") {
        PathBuf::from(rest)
    } else {
        path
    }
}

/// Ruta física real de una carpeta ya creada. Bajo MSIX (Microsoft Store) `%TEMP%` está virtualizado: la app y el
/// proceso hijo tienen que ver exactamente la misma ruta, la que devuelve `canonicalize` (MARKETPLACE_PUBLISHING.md §7.1).
fn physical_path(path: &Path) -> PathBuf {
    strip_verbatim(std::fs::canonicalize(path).unwrap_or_else(|_| path.to_path_buf()))
}

/// Una ejecución completa: guarda de «una a la vez», carpeta temporal propia y limpieza al terminar.
/// @spec REQ-08, REQ-09, REQ-11
pub fn run(state: &RunnerState, home: &Path, job: Job<'_>, limits: Limits, sink: Option<Sink>) -> Result<RunResult, String> {
    run_under(&std::env::temp_dir(), state, home, job, limits, sink)
}

/// Igual que [`run`], con la carpeta base de las temporales elegida (los tests usan una propia).
fn run_under(base: &Path, state: &RunnerState, home: &Path, job: Job<'_>, limits: Limits, sink: Option<Sink>) -> Result<RunResult, String> {
    valid_files(job.files)?;
    if !job.main.split('.').all(is_identifier) {
        return Err(format!("«{}» no vale como clase principal", job.main));
    }
    if state.shared.busy.swap(true, Ordering::SeqCst) {
        return Err("ya hay una ejecución en curso".to_string());
    }
    let cancel = Arc::new(AtomicBool::new(false));
    if let Ok(mut slot) = state.shared.cancel.lock() {
        *slot = Arc::clone(&cancel);
    }
    let input = (!job.tests && wants_input(job.files)).then(|| Arc::new(Input::new()));
    if let Ok(mut slot) = state.shared.input.lock() {
        *slot = input.clone();
    }
    // El flujo en vivo solo tiene sentido si hay entrada: sin ella, el resultado final ya lo trae todo.
    let io = Io { sink: if input.is_some() { sink } else { None }, input };
    let guard = RunGuard { state, dir: base.join(temp_name("")) };
    std::fs::create_dir_all(&guard.dir).map_err(|e| format!("no se pudo crear la carpeta temporal: {e}"))?;
    let folders = Folders::create(&physical_path(&guard.dir))?;
    let built = compile(home, &folders, job.files, limits, &cancel)?;
    if built.status == Some(0) {
        execute(home, &folders, &job, limits, &cancel, &io)
    } else {
        Ok(result_of(built, Phase::Compile, limits.compile, false, Vec::new()))
    }
}

fn temp_name(kind: &str) -> String {
    format!("dbv-java-course-{kind}{}-{}", std::process::id(), COUNTER.fetch_add(1, Ordering::SeqCst))
}

// ─── Comprobar sin ejecutar ────────────────────────────────────────────────────────────────────────

/// Resultado de compilar sin ejecutar el programa.
#[derive(Debug, Clone, Serialize)]
#[serde(rename_all = "camelCase")]
pub struct CheckResult {
    pub ok: bool,
    pub diagnostics: String,
    pub timed_out: bool,
    pub truncated: bool,
}

struct DirGuard(PathBuf);

impl Drop for DirGuard {
    fn drop(&mut self) {
        let _ = std::fs::remove_dir_all(&self.0);
    }
}

/// Una comprobación a la vez: no compite con el alumno por la CPU ni se pisa con otras de la IA.
static CHECK_LOCK: Mutex<()> = Mutex::new(());

/// Compila un programa SIN ejecutarlo, en una carpeta temporal que se borra al terminar. Lo usa la IA para comprobar
/// lo que va a enseñar.
/// @spec REQ-18
pub fn check(home: &Path, files: &[SourceFile], limits: Limits) -> Result<CheckResult, String> {
    valid_files(files)?;
    let _turn = CHECK_LOCK.lock().unwrap_or_else(|e| e.into_inner());
    let guard = DirGuard(std::env::temp_dir().join(temp_name("comprobar-")));
    std::fs::create_dir_all(&guard.0).map_err(|e| format!("no se pudo crear la carpeta temporal: {e}"))?;
    let folders = Folders::create(&physical_path(&guard.0))?;
    let built = compile(home, &folders, files, limits, &AtomicBool::new(false))?;
    Ok(CheckResult { ok: built.status == Some(0), diagnostics: built.stderr.trim().to_string(), timed_out: built.timed_out, truncated: built.truncated })
}

/// Envía una línea al programa interactivo en curso.
pub fn send_input(state: &RunnerState, text: &str) -> Result<(), String> {
    if text.len() > MAX_INPUT_LINE {
        return Err(format!("la línea es demasiado larga (más de {} KB)", MAX_INPUT_LINE / 1024));
    }
    if text.contains(['\n', '\r']) {
        return Err("una línea no puede contener saltos de línea".to_string());
    }
    let input = state.shared.input.lock().ok().and_then(|slot| slot.clone()).ok_or_else(|| "no hay ningún programa esperando entrada".to_string())?;
    if input.sent.load(Ordering::SeqCst) + text.len() + 1 > MAX_INPUT_TOTAL {
        return Err("se superó la entrada máxima de una ejecución".to_string());
    }
    let mut slot = input.stdin.lock().map_err(|_| "la entrada del programa no está disponible".to_string())?;
    let stdin = slot.as_mut().ok_or_else(|| "la entrada del programa ya está cerrada".to_string())?;
    stdin
       .write_all(text.as_bytes())
       .and_then(|()| stdin.write_all(b"\n"))
       .and_then(|()| stdin.flush())
       .map_err(|e| format!("no se pudo enviar la entrada: {e}"))?;
    input.sent.fetch_add(text.len() + 1, Ordering::SeqCst);
    input.touch();
    Ok(())
}

/// Cierra la entrada del programa interactivo (el equivalente a Ctrl+D).
pub fn close_input(state: &RunnerState) {
    if let Ok(slot) = state.shared.input.lock() {
        if let Some(input) = slot.as_ref() {
            input.close();
        }
    }
}

/// Pide que termine la ejecución en curso, si la hay.
pub fn cancel(state: &RunnerState) {
    if let Ok(slot) = state.shared.cancel.lock() {
        slot.store(true, Ordering::SeqCst);
    }
}

// ─── Comandos de Tauri ─────────────────────────────────────────────────────────────────────────────

const NO_JAVA: &str = "no se encontró Java: vuelve a instalar la aplicación";

/// El Java que se usará y su versión, o `null` si no hay ninguno.
#[tauri::command]
pub async fn runner_detect(java: tauri::State<'_, JavaHome>) -> Result<Option<JavaInfo>, String> {
    let java = java.inner().clone();
    tauri::async_runtime::spawn_blocking(move || {
        java.path.and_then(|home| {
            let output = prepare(&home, "java", &std::env::temp_dir()).arg("--version").output().ok()?;
            let version = String::from_utf8_lossy(&output.stdout).lines().next().unwrap_or_default().to_string();
            output.status.success().then_some(JavaInfo { version, bundled: java.bundled })
        })
    })
    .await
    .map_err(|e| e.to_string())
}

/// Lo que se emite al frontend mientras un programa interactivo escribe.
#[derive(Clone, Serialize)]
struct OutputEvent {
    stream: String,
    text: String,
}

fn event_sink(app: tauri::AppHandle) -> Sink {
    Arc::new(move |stream: &str, text: &str| {
        let _ = app.emit("runner-output", OutputEvent { stream: stream.to_string(), text: text.to_string() });
    })
}

/// La clase con la que se escriben las pruebas del curso.
pub const COMPROBAR: &str = include_str!("../../curso/comun/java/Comprobar.java");

/// Añade `Comprobar.java` si algún fichero la usa y no viene ya.
pub fn with_comprobar(mut files: Vec<SourceFile>) -> Vec<SourceFile> {
    if files.iter().any(|f| f.texto.contains("Comprobar.")) && !files.iter().any(|f| f.ruta == "Comprobar.java") {
        files.push(SourceFile { ruta: "Comprobar.java".into(), texto: COMPROBAR.into() });
    }
    files
}

/// Compila y ejecuta los ficheros del alumno. `main` es la clase con `main`; `tests`, si son las pruebas de un ejercicio.
#[tauri::command]
pub async fn runner_run(app: tauri::AppHandle, state: tauri::State<'_, RunnerState>, files: Vec<SourceFile>, main: String, tests: bool) -> Result<RunResult, String> {
    let home = app.state::<JavaHome>().path.clone().ok_or_else(|| NO_JAVA.to_string())?;
    let state = state.inner().clone();
    let sink = event_sink(app);
    let files = with_comprobar(files);
    tauri::async_runtime::spawn_blocking(move || run(&state, &home, Job { files: &files, main: &main, tests }, Limits::default(), Some(sink)))
        .await
        .map_err(|e| e.to_string())?
}

/// Envía una línea de entrada al programa en curso.
#[tauri::command]
pub fn runner_send_input(state: tauri::State<'_, RunnerState>, text: String) -> Result<(), String> {
    send_input(state.inner(), &text)
}

/// Cierra la entrada del programa en curso.
#[tauri::command]
pub fn runner_close_input(state: tauri::State<'_, RunnerState>) {
    close_input(state.inner());
}

/// Detiene la ejecución en curso.
#[tauri::command]
pub fn runner_cancel(state: tauri::State<'_, RunnerState>) {
    cancel(state.inner());
}

#[cfg(test)]
#[path = "runner_tests.rs"]
mod tests;
