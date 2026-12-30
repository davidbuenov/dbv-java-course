// =============================================================================
// dbv-java-course — Fase 0: ejecutor por la entrada estándar, para la prueba de interfaz
// Copyright (c) 2026 David Bueno Vallejo
// Licensed under the MIT License. See LICENSE for details.
// Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
// =============================================================================

use std::path::Path;

use fase0_lib::ejecutor::{compilar_y_ejecutar, Fichero};

#[derive(serde::Deserialize)]
struct Peticion {
    ficheros: Vec<Fichero>,
    principal: String,
}

fn main() -> Result<(), String> {
    let p: Peticion = serde_json::from_reader(std::io::stdin()).map_err(|e| e.to_string())?;
    let java = Path::new(env!("CARGO_MANIFEST_DIR")).join("recursos/java");
    let r = compilar_y_ejecutar(&java, &p.ficheros, &p.principal)?;
    println!("{}", serde_json::to_string(&r).map_err(|e| e.to_string())?);
    Ok(())
}
