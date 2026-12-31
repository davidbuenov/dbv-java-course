// =============================================================================
// dbv-java-course — Pruebas del ejecutor de Java
// Copyright (c) 2026 David Bueno Vallejo
// Licensed under the MIT License. See LICENSE for details.
// Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
// =============================================================================
//
// Compilan y ejecutan de verdad con el Java de la app (`npm run java`). Si no hay ninguno, fallan: un «omitido»
// escondería que no se ha comprobado nada.
//
// @spec REQ-08, REQ-09, REQ-10, REQ-11

use super::*;

fn home() -> PathBuf {
    find_java(None).path.expect("no hay Java: ejecuta «npm run java»")
}

fn file(route: &str, text: &str) -> SourceFile {
    SourceFile { ruta: route.to_string(), texto: text.to_string() }
}

fn program(body: &str) -> Vec<SourceFile> {
    vec![file("Main.java", &format!("import java.util.*;\npublic class Main {{\n  public static void main(String[] args) throws Exception {{\n    {body}\n  }}\n}}\n"))]
}

fn quick() -> Limits {
    Limits { run: Duration::from_secs(8), output_bytes: 4 * 1024, ..Limits::default() }
}

fn go(files: &[SourceFile], main: &str, limits: Limits) -> Result<RunResult, String> {
    run(&RunnerState::default(), &home(), Job { files, main, tests: false }, limits, None)
}

#[test]
fn three_public_classes_with_accents_and_a_package_run_together() {
    let files = [
        file("clinica/Señal.java", "package clinica;\npublic class Señal {\n  public String texto() { return \"37 °C\"; }\n}\n"),
        file("clinica/Medida.java", "package clinica;\npublic class Medida {\n  public Señal señal() { return new Señal(); }\n}\n"),
        file("Main.java", "import clinica.Medida;\npublic class Main {\n  public static void main(String[] args) { System.out.println(new Medida().señal().texto()); }\n}\n"),
    ];
    let r = go(&files, "Main", quick()).unwrap();
    assert!(r.success && r.phase == Phase::Run, "{}", r.stderr);
    assert_eq!(r.stdout.trim_end(), "37 °C");
}

#[test]
fn a_compile_error_names_the_file_and_the_line_in_english() {
    let r = go(&program("int x = \"hola\";"), "Main", quick()).unwrap();
    assert!(!r.success && r.phase == Phase::Compile);
    assert!(r.stderr.starts_with("Main.java:4: error: incompatible types: String cannot be converted to int"), "{}", r.stderr);
}

#[test]
fn an_exception_is_a_failed_run_with_its_trace() {
    let r = go(&program("String s = null; System.out.println(s.length());"), "Main", quick()).unwrap();
    assert!(!r.success && r.phase == Phase::Run);
    assert_eq!(r.exit_code, Some(1));
    assert!(r.stderr.contains("NullPointerException") && r.stderr.contains("Main.java:4"), "{}", r.stderr);
}

#[test]
fn an_infinite_loop_is_stopped_by_the_time_limit() {
    let r = go(&program("while (true) { }"), "Main", Limits { run: Duration::from_secs(1), ..quick() }).unwrap();
    assert!(r.timed_out && !r.success);
    assert_eq!(r.limit_secs, 1);
}

#[test]
fn a_program_that_eats_all_memory_ends_without_taking_the_app_down() {
    let r = go(&program("List<byte[]> l = new ArrayList<>(); while (true) l.add(new byte[10_000_000]);"), "Main", quick()).unwrap();
    assert!(!r.success && r.stderr.contains("OutOfMemoryError"), "{}", r.stderr);
}

#[test]
fn too_much_output_is_cut_and_flagged() {
    let r = go(&program("for (int i = 0; i < 100_000; i++) System.out.println(\"línea\");"), "Main", quick()).unwrap();
    assert!(r.success && r.truncated);
    assert!(r.stdout.len() <= 4 * 1024 + 3);
}

#[test]
fn the_program_does_not_see_the_users_environment() {
    std::env::set_var("CLAVE_DE_PRUEBA", "secreto");
    let r = go(&program("System.out.println(System.getenv(\"CLAVE_DE_PRUEBA\") + \" \" + System.getenv(\"HOME\"));"), "Main", quick()).unwrap();
    assert_eq!(r.stdout.trim_end(), "null null");
}

#[test]
fn a_program_reads_its_data_file_and_shows_what_it_writes() {
    let mut files = program("var l = java.nio.file.Files.readAllLines(java.nio.file.Path.of(\"citas.txt\")); java.nio.file.Files.writeString(java.nio.file.Path.of(\"informe.txt\"), \"son \" + l.size());");
    files.push(file("citas.txt", "Ana\nLuis\n"));
    let r = go(&files, "Main", quick()).unwrap();
    assert!(r.success, "{}", r.stderr);
    assert_eq!(r.files, [file("informe.txt", "son 2")]);
}

#[test]
fn an_interactive_program_receives_lines_and_its_output_arrives_live() {
    let state = RunnerState::default();
    let seen = Arc::new(Mutex::new(String::new()));
    let sink: Sink = {
        let (state, seen) = (state.clone(), seen.clone());
        Arc::new(move |_, text| {
            let mut seen = seen.lock().unwrap();
            let asked = seen.contains("Nombre: ");
            seen.push_str(text);
            if !asked && seen.contains("Nombre: ") {
                send_input(&state, "Iñaki").unwrap();
            }
        })
    };
    let files = program("Scanner s = new Scanner(System.in); System.out.print(\"Nombre: \"); System.out.println(\"Hola, \" + s.nextLine());");
    let r = run(&state, &home(), Job { files: &files, main: "Main", tests: false }, quick(), Some(sink)).unwrap();
    assert!(r.success && r.live, "{}", r.stderr);
    assert!(seen.lock().unwrap().contains("Hola, Iñaki"));
    assert!(send_input(&state, "tarde").is_err(), "sin programa en marcha no hay a quién enviar");
}

#[test]
fn a_silent_interactive_program_stops_after_the_idle_limit() {
    let limits = Limits { idle: Duration::from_secs(1), ..quick() };
    let r = go(&program("new Scanner(System.in).nextLine();"), "Main", limits).unwrap();
    assert!(r.timed_out);
}

#[test]
fn cancel_stops_the_program_and_frees_the_runner() {
    let state = RunnerState::default();
    let other = state.clone();
    let files = program("while (true) { }");
    let runner = thread::spawn(move || run(&other, &home(), Job { files: &files, main: "Main", tests: false }, quick(), None));
    while !state.shared.busy.load(Ordering::SeqCst) {
        thread::sleep(POLL);
    }
    assert!(run(&state, &home(), Job { files: &program(""), main: "Main", tests: false }, quick(), None).is_err(), "solo una a la vez");
    cancel(&state);
    let r = runner.join().unwrap().unwrap();
    assert!(r.cancelled && !r.timed_out);
    assert!(run(&state, &home(), Job { files: &program(""), main: "Main", tests: false }, quick(), None).unwrap().success);
}

#[test]
fn the_temporary_folder_disappears() {
    let base = tempfile::tempdir().unwrap();
    run_under(base.path(), &RunnerState::default(), &home(), Job { files: &program(""), main: "Main", tests: false }, quick(), None).unwrap();
    assert_eq!(std::fs::read_dir(base.path()).unwrap().count(), 0);
}

#[test]
fn routes_cannot_leave_the_folder() {
    for bad in ["../A.java", "/tmp/A.java", "a/../A.java", "A.class", "A.java/", ".java", "CON.java", "a b.java", "C:\\A.java", "datos/x.txt", "x.sh", "..txt"] {
        assert!(valid_route(bad).is_err(), "{bad}");
    }
    for good in ["Paciente.java", "clinica/Señal.java", "citas.txt", "datos.csv"] {
        assert!(valid_route(good).is_ok(), "{good}");
    }
}

#[test]
fn repeated_files_are_refused_even_if_only_the_case_changes() {
    assert!(valid_files(&[file("A.java", ""), file("a.java", "")]).is_err());
    assert!(valid_files(&[file("x/A.java", ""), file("X/B.java", "")]).is_err());
    assert!(valid_files(&[file("x/A.java", ""), file("x/B.java", "")]).is_ok());
    assert!(valid_files(&[file("citas.txt", "")]).is_err(), "hace falta algún .java");
}

#[test]
fn a_text_is_split_into_files_by_its_marks() {
    let files = split_files("// Paciente.java\npublic class Paciente { }\n// Main.java\npublic class Main { }\n");
    assert_eq!(files, [file("Paciente.java", "public class Paciente { }\n"), file("Main.java", "public class Main { }\n")]);
    assert_eq!(split_files("\n// un comentario\nclass B { }\npublic class A { }\n")[0].ruta, "A.java");
    assert_eq!(split_files("void main() { }\n")[0].ruta, "Principal.java");
}

#[test]
fn checking_compiles_without_running() {
    let marker = std::env::temp_dir().join(temp_name("marca-"));
    let body = format!("java.nio.file.Files.writeString(java.nio.file.Path.of(\"{}\"), \"x\");", marker.to_string_lossy().replace('\\', "/"));
    assert!(check(&home(), &program(&body), quick()).unwrap().ok);
    assert!(!marker.exists());
    let bad = check(&home(), &program("int x = ;"), quick()).unwrap();
    assert!(!bad.ok && bad.diagnostics.contains("illegal start of expression"), "{}", bad.diagnostics);
}

#[test]
fn the_bundled_java_wins_over_an_installed_one() {
    let base = tempfile::tempdir().unwrap();
    let fake = |name: &str| {
        let home = base.path().join(name);
        std::fs::create_dir_all(home.join("bin")).unwrap();
        for t in ["java", "javac"] {
            std::fs::write(tool(&home, t), "").unwrap();
        }
        home
    };
    let (own, other, missing) = (fake("incluido"), fake("instalado"), base.path().join("nada"));
    let found = locate(&[missing.clone(), own.clone()], std::slice::from_ref(&other));
    assert_eq!((found.path, found.bundled), (Some(own), true));
    let found = locate(std::slice::from_ref(&missing), std::slice::from_ref(&other));
    assert_eq!((found.path, found.bundled), (Some(other), false));
    assert_eq!(locate(&[missing], &[PathBuf::from("/usr")]).path, None);
}

/// El JSON que recibe la ventana es el de `tests/contrato/no-compila.json`; `ejecutores.test.js` lee ese mismo fichero.
/// Sin esto, los dos lados pueden pasar sus pruebas y no entenderse.
#[test]
fn the_window_receives_the_agreed_json() {
    let outcome = Outcome { status: Some(1), stdout: String::new(), stderr: "Main.java:4: error: ';' expected\n".into(), timed_out: false, cancelled: false, truncated: false };
    let r = result_of(outcome, Phase::Compile, Duration::from_secs(20), false, vec![file("notas.txt", "hola")]);
    let agreed: serde_json::Value = serde_json::from_str(include_str!("../../tests/contrato/no-compila.json")).unwrap();
    assert_eq!(serde_json::to_value(r).unwrap(), agreed);
    assert_eq!(serde_json::to_value(Phase::Run).unwrap(), "run");
}
