public class Pruebas {
    public static void main(String[] args) {
        Material silla = new Material("S-07", "silla");
        Comprobar.igual("nace libre", Estado.LIBRE, silla.getEstado());
        Comprobar.igual("se escribe", "S-07 silla (LIBRE)", silla.toString());
        Comprobar.lanza("devolver lo que está libre", IllegalStateException.class, () -> silla.devolver(false));
        Comprobar.lanza("reparar lo que está libre", IllegalStateException.class, () -> silla.reparar());
        silla.prestar();
        Comprobar.lanza("prestar dos veces", IllegalStateException.class, () -> silla.prestar());
        Comprobar.igual("sigue prestada", Estado.PRESTADO, silla.getEstado());
        silla.devolver(true);
        Comprobar.igual("vuelve rota", Estado.EN_TALLER, silla.getEstado());
        Comprobar.lanza("no se presta desde el taller", IllegalStateException.class, () -> silla.prestar());
        silla.reparar();
        silla.prestar();
        silla.devolver(false);
        Comprobar.igual("vuelve bien", Estado.LIBRE, silla.getEstado());
        Prestamo p = new Prestamo("S-07", "Omar", 100);
        Comprobar.igual("a los 30 días, sin retraso", 0, p.retraso(130));
        Comprobar.igual("a los 31, uno", 1, p.retraso(131));
        Comprobar.igual("recién prestado", 0, p.retraso(100));
    }
}
