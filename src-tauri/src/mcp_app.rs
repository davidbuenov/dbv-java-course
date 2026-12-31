// =============================================================================
// dbv-java-course — Servidor MCP: pegamento con la ventana de Tauri (REQ-23)
// Copyright (c) 2026 David Bueno Vallejo
// Licensed under the MIT License. See LICENSE for details.
// Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
// =============================================================================
//
// Arranca el canal local (`mcp_bridge`) al abrir la aplicación y conecta cada herramienta con quien la atiende:
//   · de interfaz → evento `mcp-request` `{id, tool, args}`; la ventana contesta con el comando `mcp_reply(id, value)`;
//   · de comprobación → `rustc` o clippy, sin ejecutar el programa (`runner::check_code`).
// Al cerrar la aplicación se borra el fichero de descubrimiento (testigo y canal) para que no quede un testigo viejo.
//
// @spec REQ-23

use std::path::Path;
use std::sync::Arc;
use std::time::Duration;

use serde_json::{json, Value};
use tauri::{AppHandle, Emitter, Manager, State};

use crate::mcp::{app_data_dir, server_spec};
use crate::mcp_bridge::{listen, new_endpoint, read_discovery, remove_discovery, write_discovery, AskFuture, Bridge, Discovery, Hooks};
use crate::runner::{check, split_files, JavaHome, Limits, SourceFile, COMPROBAR};

/// Lo que la aplicación guarda del servidor MCP mientras está abierta.
pub struct McpState {
    bridge: Arc<Bridge>,
    endpoint: String,
}

fn ask_window(app: AppHandle, bridge: Arc<Bridge>) -> Box<dyn Fn(String, Value) -> AskFuture + Send + Sync> {
    Box::new(move |tool, args| {
        let (app, bridge) = (app.clone(), bridge.clone());
        Box::pin(async move {
            let (id, answer, _guard) = bridge.register();
            app.emit("mcp-request", json!({ "id": id, "tool": tool, "args": args })).map_err(|e| e.to_string())?;
            answer.await.map_err(|_| "la ventana no contestó".to_string())
        })
    })
}

/// La clase de comprobación que el curso añade a las pruebas (la misma que usan los ejercicios).

fn field(args: &Value, name: &str) -> String {
    args.get(name).and_then(Value::as_str).unwrap_or_default().to_string()
}

/// Comprueba un ejercicio propuesto: la solución y el código inicial deben compilar con las pruebas, sin ejecutar nada.
/// Devuelve `{ok, parte, diagnostics}` con `parte` = `solucion` o `inicial` (la primera que falla) o `null`.
/// @spec REQ-18
pub fn check_proposal(java: &Path, args: &Value) -> Result<Value, String> {
    let mut tests = split_files(&field(args, "pruebas"));
    tests.push(SourceFile { ruta: "Comprobar.java".into(), texto: COMPROBAR.into() });
    let mut answer = json!({ "ok": true, "parte": null, "diagnostics": "" });
    for part in ["solucion", "inicial"] {
        let files = [split_files(&field(args, part)), tests.clone()].concat();
        let result = check(java, &files, Limits::default())?;
        if !result.ok {
            answer = json!({ "ok": false, "parte": part, "diagnostics": result.diagnostics });
            break;
        }
    }
    Ok(answer)
}

fn check_in_rust(app: AppHandle) -> Box<dyn Fn(String, Value) -> AskFuture + Send + Sync> {
    Box::new(move |tool, args| {
        let java = app.try_state::<JavaHome>().and_then(|state| state.path.clone());
        Box::pin(async move {
            tauri::async_runtime::spawn_blocking(move || {
                let Some(java) = java else {
                    return Err("La aplicación no encuentra Java: no se puede comprobar el código.".to_string());
                };
                if tool == "proponer_ejercicio" {
                    return check_proposal(&java, &args);
                }
                check(&java, &split_files(&field(&args, "codigo")), Limits::default()).and_then(|result| serde_json::to_value(result).map_err(|e| e.to_string()))
            })
            .await
            .map_err(|e| e.to_string())?
        })
    })
}

/// Abre el canal y escribe el fichero de descubrimiento cuando ya escucha. Devuelve el estado que gestiona Tauri.
pub fn start(app: &AppHandle) -> Result<McpState, String> {
    let data_dir = app_data_dir().ok_or("no se encontró la carpeta de datos")?;
    let bridge = Arc::new(Bridge::new(Bridge::random_token()?));
    let endpoint = new_endpoint(&data_dir)?;
    let hooks = Arc::new(Hooks {
        ask: ask_window(app.clone(), bridge.clone()),
        check: check_in_rust(app.clone()),
        on_agent: Box::new({
            let app = app.clone();
            move || {
                let _ = app.emit("mcp-agent", json!({}));
            }
        }),
    });
    let listening = bridge.clone();
    let (listen_endpoint, listen_bridge) = (endpoint.clone(), bridge.clone());
    tauri::async_runtime::spawn(async move {
        if let Err(error) = listen(listen_endpoint, listen_bridge, hooks).await {
            eprintln!("el canal del servidor MCP se cerró: {error}");
        }
    });
    let discovery = Discovery { endpoint: endpoint.clone(), token: bridge.token().to_string() };
    tauri::async_runtime::spawn(async move {
        // El fichero solo aparece cuando el canal ya escucha: un agente que lo lea no se encuentra con una puerta cerrada.
        for _ in 0..200 {
            if listening.is_listening() {
                if let Err(error) = write_discovery(&data_dir, &discovery) {
                    eprintln!("no se pudo escribir el descubrimiento del servidor MCP: {error}");
                }
                return;
            }
            tokio::time::sleep(Duration::from_millis(25)).await;
        }
        eprintln!("el canal del servidor MCP no llegó a escuchar");
    });
    Ok(McpState { bridge, endpoint })
}

/// Al cerrar: borra el socket y el testigo para que un agente no intente usar un canal que ya no existe. El testigo solo
/// se borra si sigue siendo el de esta instancia (otra ventana abierta después habrá escrito el suyo).
pub fn stop(state: Option<&McpState>) {
    let Some(state) = state else { return };
    let _ = std::fs::remove_file(&state.endpoint);
    if let Some(dir) = app_data_dir() {
        if read_discovery(&dir).is_some_and(|d| d.token == state.bridge.token()) {
            remove_discovery(&dir);
        }
    }
}

/// La ventana contesta a una pregunta del servidor MCP (`mcp-request`).
#[tauri::command]
pub fn mcp_reply(state: State<'_, McpState>, id: u64, value: Value) -> bool {
    state.bridge.resolve(id, value)
}

/// La entrada de `mcpServers` que se pasa al agente en `session/new` (ACP): este mismo ejecutable con `--mcp`.
#[tauri::command]
pub fn mcp_server_spec() -> Result<Value, String> {
    let exe = std::env::current_exe().map_err(|e| format!("no se encontró el ejecutable: {e}"))?;
    Ok(server_spec(&exe))
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::runner::find_java;

    #[test]
    fn a_proposed_exercise_must_compile_with_its_tests() {
        let java = find_java(None).path.expect("no hay Java: ejecuta «npm run java»");
        let pruebas = "public class Pruebas {\n  public static void main(String[] args) { Comprobar.igual(\"doble de 2\", 4, Doble.de(2)); }\n}\n";
        let good = json!({ "inicial": "public class Doble {\n  static int de(int x) { return 0; } // TODO\n}\n", "solucion": "public class Doble {\n  static int de(int x) { return 2 * x; }\n}\n", "pruebas": pruebas });
        assert_eq!(check_proposal(&java, &good).unwrap()["ok"], true);
        let bad = json!({ "inicial": "public class Doble { }\n", "solucion": good["solucion"], "pruebas": pruebas });
        let answer = check_proposal(&java, &bad).unwrap();
        assert_eq!((answer["ok"].clone(), answer["parte"].clone()), (json!(false), json!("inicial")));
        assert!(answer["diagnostics"].as_str().unwrap().contains("cannot find symbol"));
    }
}
