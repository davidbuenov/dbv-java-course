// =============================================================================
// dbv-java-course — Fase 0: órdenes de la interfaz y autoprueba de la app empaquetada
// Copyright (c) 2026 David Bueno Vallejo
// Licensed under the MIT License. See LICENSE for details.
// Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
// =============================================================================
//
// `--autoprueba <salida.json>`: compila y ejecuta un ejemplo con el Java incluido, escribe el resultado y cierra.
//
// @spec REQ-08, REQ-09

pub mod ejecutor;

use std::path::{Path, PathBuf};

use ejecutor::{Fichero, Resultado};
use tauri::{AppHandle, Manager};

const EJEMPLO: [(&str, &str); 3] = [
    ("Medida.java", "public class Medida {\n  public String texto() { return \"37 °C\"; }\n}\n"),
    ("Señal.java", "public class Señal {\n  public Medida medida() { return new Medida(); }\n}\n"),
    ("Principal.java", "public class Principal {\n  public static void main(String[] args) {\n    System.out.println(new Señal().medida().texto());\n    System.out.println(System.getProperty(\"java.home\"));\n  }\n}\n"),
];

fn carpeta_java(app: &AppHandle) -> Result<PathBuf, String> {
    app.path().resource_dir().map(|d| d.join("java")).map_err(|e| e.to_string())
}

#[tauri::command]
async fn ejecutar(app: AppHandle, ficheros: Vec<Fichero>, principal: String) -> Result<Resultado, String> {
    let java = carpeta_java(&app)?;
    tauri::async_runtime::spawn_blocking(move || ejecutor::compilar_y_ejecutar(&java, &ficheros, &principal))
        .await
        .map_err(|e| e.to_string())?
}

fn misma_carpeta(a: &Path, b: &Path) -> bool {
    matches!((a.canonicalize(), b.canonicalize()), (Ok(a), Ok(b)) if a == b)
}

fn autoprueba(app: &AppHandle, salida: &str) -> bool {
    let hecho = carpeta_java(app).and_then(|java| {
        let ficheros: Vec<Fichero> = EJEMPLO.iter().map(|(r, t)| Fichero { ruta: (*r).into(), texto: (*t).into() }).collect();
        let r = ejecutor::compilar_y_ejecutar(&java, &ficheros, "Principal")?;
        let mut lineas = r.salida.lines();
        let texto_bien = lineas.next() == Some("37 °C");
        let java_usado = lineas.next().unwrap_or_default().to_string();
        let java_incluido = misma_carpeta(Path::new(&java_usado), &java);
        Ok((texto_bien && java_incluido, serde_json::json!({
            "ok": texto_bien && java_incluido, "java_usado": java_usado, "java_incluido": java_incluido, "resultado": r,
        })))
    });
    let (ok, informe) = hecho.unwrap_or_else(|e| (false, serde_json::json!({ "ok": false, "error": e })));
    std::fs::write(salida, format!("{informe:#}")).is_ok() && ok
}

pub fn run() {
    let argumentos: Vec<String> = std::env::args().collect();
    let destino = argumentos.iter().position(|a| a == "--autoprueba").and_then(|i| argumentos.get(i + 1)).cloned();
    #[allow(clippy::expect_used)]
    tauri::Builder::default()
        .invoke_handler(tauri::generate_handler![ejecutar])
        .setup(move |app| {
            if let Some(salida) = destino {
                let app = app.handle().clone();
                std::thread::spawn(move || app.exit(if autoprueba(&app, &salida) { 0 } else { 1 }));
            }
            Ok(())
        })
        .run(tauri::generate_context!())
        .expect("no se pudo iniciar la app");
}
