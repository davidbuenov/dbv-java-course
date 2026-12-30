// =============================================================================
// dbv-java-course — Autoprueba de la app empaquetada
// Copyright (c) 2026 David Bueno Vallejo
// Licensed under the MIT License. See LICENSE for details.
// Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
// =============================================================================
//
// `--autoprueba <salida.json>`: compila y ejecuta un programa de tres clases con el Java de la app, comprueba que ha
// usado el incluido y no otro del equipo, escribe el resultado y cierra. Sirve para probar cada paquete (.dmg, .deb,
// .AppImage, MSIX) sin abrirlo a mano.
//
// @spec REQ-08, REQ-09

use std::path::Path;

use serde_json::{json, Value};
use tauri::AppHandle;

use crate::runner::{run, split_files, JavaHome, Job, Limits, RunnerState};

const EJEMPLO: &str = "// Medida.java
public class Medida {
  public String texto() { return \"37 °C\"; }
}
// Señal.java
public class Señal {
  public Medida medida() { return new Medida(); }
}
// Main.java
public class Main {
  public static void main(String[] args) {
    System.out.println(new Señal().medida().texto());
    System.out.println(System.getProperty(\"java.home\"));
  }
}
";

/// La ruta del informe si se arrancó con `--autoprueba <ruta>`.
pub fn requested(args: &[String]) -> Option<String> {
    args.iter().position(|a| a == "--autoprueba").and_then(|i| args.get(i + 1)).cloned()
}

fn same_folder(a: &Path, b: &Path) -> bool {
    matches!((a.canonicalize(), b.canonicalize()), (Ok(a), Ok(b)) if a == b)
}

/// El informe: `ok` solo si la salida es la esperada y Java es el incluido.
pub fn report(java: &JavaHome) -> Value {
    let done = java.path.as_ref().ok_or_else(|| "no hay Java".to_string()).and_then(|home| {
        let result = run(&RunnerState::default(), home, Job { files: &split_files(EJEMPLO), main: "Main", tests: false }, Limits::default(), None)?;
        let mut lines = result.stdout.lines();
        let text_ok = lines.next() == Some("37 °C");
        let used = lines.next().unwrap_or_default().to_string();
        let own = java.bundled && same_folder(Path::new(&used), home);
        Ok(json!({ "ok": text_ok && own, "java": used, "incluido": own, "resultado": result }))
    });
    done.unwrap_or_else(|error: String| json!({ "ok": false, "error": error }))
}

/// Hace la autoprueba en otro hilo y cierra la app: código 0 si todo fue bien.
pub fn start(app: AppHandle, java: JavaHome, output: String) {
    std::thread::spawn(move || {
        let informe = report(&java);
        let written = std::fs::write(output, format!("{informe:#}")).is_ok();
        app.exit(i32::from(!(written && informe["ok"] == true)));
    });
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::runner::find_java;

    #[test]
    fn the_sample_runs_with_the_apps_own_java() {
        let informe = report(&find_java(None));
        assert_eq!(informe["ok"], true, "{informe:#}");
    }

    #[test]
    fn without_java_it_reports_a_failure() {
        assert_eq!(report(&JavaHome::default())["ok"], false);
    }

    #[test]
    fn the_output_path_comes_from_the_arguments() {
        let args = |list: &[&str]| list.iter().map(|a| (*a).to_string()).collect::<Vec<_>>();
        assert_eq!(requested(&args(&["app", "--autoprueba", "x.json"])), Some("x.json".into()));
        assert_eq!(requested(&args(&["app", "--autoprueba"])), None);
        assert_eq!(requested(&args(&["app"])), None);
    }
}
