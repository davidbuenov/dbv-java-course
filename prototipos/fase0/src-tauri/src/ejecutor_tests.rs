// =============================================================================
// dbv-java-course — Fase 0: pruebas del ejecutor con el Java reducido
// Copyright (c) 2026 David Bueno Vallejo
// Licensed under the MIT License. See LICENSE for details.
// Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
// =============================================================================
//
// Necesitan `npm run java`. @spec REQ-08, REQ-09, REQ-11

use super::*;

fn java() -> PathBuf {
    Path::new(env!("CARGO_MANIFEST_DIR")).join("recursos/java")
}

fn f(ruta: &str, texto: &str) -> Fichero {
    Fichero { ruta: ruta.into(), texto: texto.into() }
}

fn principal(cuerpo: &str) -> Fichero {
    f("Principal.java", &format!("public class Principal {{\n  public static void main(String[] args) {{\n    {cuerpo}\n  }}\n}}\n"))
}

#[test]
fn ejecuta_con_el_java_incluido_y_respeta_las_tildes() {
    let r = compilar_y_ejecutar(&java(), &[principal("System.out.println(\"¡Año ñ €! \" + System.getProperty(\"java.home\"));")], "Principal").unwrap();
    assert!(r.compila, "{}", r.errores_texto);
    assert!(r.salida.starts_with("¡Año ñ €! "), "{}", r.salida);
    let usado = r.salida.trim().trim_start_matches("¡Año ñ €! ").to_string();
    assert_eq!(Path::new(&usado).canonicalize().unwrap(), java().canonicalize().unwrap());
}

#[test]
fn tres_clases_publicas_compilan_juntas() {
    let r = compilar_y_ejecutar(
        &java(),
        &[
            f("Medida.java", "public class Medida {\n  public int valor() { return 7; }\n}\n"),
            f("Paciente.java", "public class Paciente {\n  public Medida medida() { return new Medida(); }\n}\n"),
            principal("System.out.println(new Paciente().medida().valor());"),
        ],
        "Principal",
    )
    .unwrap();
    assert_eq!((r.compila, r.salida.trim()), (true, "7"), "{}", r.errores_texto);
}

#[test]
fn paquetes_y_nombres_con_tilde() {
    let r = compilar_y_ejecutar(
        &java(),
        &[
            f("clinica/Señal.java", "package clinica;\npublic class Señal {\n  public String toString() { return \"señal\"; }\n}\n"),
            f("clinica/app/Inicio.java", "package clinica.app;\nimport clinica.Señal;\npublic class Inicio {\n  public static void main(String[] a) { System.out.println(new Señal()); }\n}\n"),
        ],
        "clinica.app.Inicio",
    )
    .unwrap();
    assert_eq!((r.compila, r.salida.trim()), (true, "señal"), "{}", r.errores_texto);
}

#[test]
fn cada_error_dice_su_fichero_y_su_linea() {
    let r = compilar_y_ejecutar(
        &java(),
        &[
            f("Medida.java", "public class Medida {\n  public int valor() { return \"siete\"; }\n}\n"),
            f("Paciente.java", "public class Paciente {\n\n  Medida m = new Medidas();\n}\n"),
            principal("System.out.println(1);"),
        ],
        "Principal",
    )
    .unwrap();
    assert!(!r.compila);
    let sitios: Vec<_> = r.errores.iter().map(|e| (e.ruta.as_str(), e.linea, e.columna)).collect();
    assert!(sitios.contains(&("Medida.java", 2, 31)), "{sitios:?}\n{}", r.errores_texto);
    assert!(sitios.contains(&("Paciente.java", 3, 18)), "{sitios:?}\n{}", r.errores_texto);
}

#[test]
fn un_bucle_infinito_se_detiene() {
    let inicio = Instant::now();
    let r = ejecutar_con_limite(&java(), &[principal("while (true) { System.out.println(\"x\"); }")], "Principal", Duration::from_secs(1)).unwrap();
    assert!(r.fuera_de_tiempo);
    assert!(r.salida.len() as u64 <= MAX_SALIDA);
    assert!(inicio.elapsed() < Duration::from_secs(20));
}

#[test]
fn una_excepcion_conserva_la_salida_y_la_traza() {
    let r = compilar_y_ejecutar(&java(), &[principal("System.out.println(\"antes\"); Object o = null; o.toString();")], "Principal").unwrap();
    assert_eq!((r.compila, r.codigo, r.salida.trim()), (true, Some(1), "antes"));
    assert!(r.errores_texto.contains("NullPointerException") && r.errores_texto.contains("Principal.java:3"), "{}", r.errores_texto);
}

#[test]
fn rechaza_rutas_peligrosas_o_ambiguas() {
    for mala in ["../Fuera.java", "/tmp/Fuera.java", "C:\\Fuera.java", "a\\B.java", "a//B.java", "./B.java", "Hola", "Hola.txt", ".java", "1Hola.java", "Con.java", "aux/Hola.java", "Com1.java", "-d.java", "@args.java", "Sen\u{303}al.java"] {
        assert!(validar_ruta(mala).is_err(), "se admitió {mala}");
    }
    assert!(validar(&[f("Hola.java", ""), f("hola.java", "")]).is_err());
    assert!(validar(&[f("Hola.java", ""), f("Hola.java", "")]).is_err());
    assert!(validar(&[f("Modelo/A.java", ""), f("modelo/B.java", "")]).is_err());
    assert!(validar(&[f("modelo/A.java", ""), f("modelo/B.java", ""), f("Señal.java", "")]).is_ok());
    assert!(validar(&[]).is_err());
}
