public class Pruebas {
    public static void main(String[] args) {
        Comprobar.igual("normal", new Material("S-07", "silla de ruedas", 14.5), Lector.leer("S-07; silla de ruedas ;14.5"));
        Comprobar.igual("con espacios", new Material("M-02", "muleta", 0.8), Lector.leer("  M-02 ;muleta; 0.8 "));
        Comprobar.lanza("faltan campos", IllegalArgumentException.class, () -> Lector.leer("S-07;silla"));
        Comprobar.lanza("sobran campos", IllegalArgumentException.class, () -> Lector.leer("S-07;silla;3;"));
        String mensaje = "";
        try {
            Lector.leer("S-07;silla;mucho");
        } catch (IllegalArgumentException e) {
            mensaje = e.getMessage();
        }
        Comprobar.cierto("el mensaje incluye la línea: " + mensaje, mensaje.contains("S-07;silla;mucho"));
    }
}
