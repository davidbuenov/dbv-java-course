public class Pruebas {
    public static void main(String[] args) {
        Almacen a = new Almacen();
        Material s7 = new Material("S-07", "silla");
        Material m2 = new Material("M-02", "muleta");
        Material m3 = new Material("M-03", "muleta");
        a.guardar(s7);
        a.guardar(m2);
        a.guardar(m3);
        a.guardar(new Material("A-01", "andador"));
        Comprobar.lanza("código repetido", IllegalArgumentException.class, () -> a.guardar(new Material("S-07", "otra")));
        Comprobar.lanza("código inexistente", IllegalArgumentException.class, () -> a.prestar("X-99", "Omar", 1));
        a.prestar("S-07", "Omar", 10);
        Comprobar.igual("la silla queda prestada", Estado.PRESTADO, s7.getEstado());
        Comprobar.lanza("ya prestada", IllegalStateException.class, () -> a.prestar("S-07", "Eva", 10));
        a.prestar("M-02", "Omar", 12);
        Comprobar.lanza("el tercero no", IllegalStateException.class, () -> a.prestar("M-03", "Omar", 12));
        Comprobar.igual("y la muleta sigue libre", Estado.LIBRE, m3.getEstado());
        a.prestar("M-03", "Eva", 12);
        Comprobar.igual("nadie se retrasa el día 40", "[]", "" + a.retrasados(40));
        java.util.List<Prestamo> tarde = a.retrasados(50);
        Comprobar.igual("primero el que más tarda", "S-07", tarde.get(0).codigo());
        Comprobar.igual("empate: por código", "M-02", tarde.get(1).codigo());
        Comprobar.igual("son tres", 3, tarde.size());
        Comprobar.lanza("Eva va con retraso", IllegalStateException.class, () -> a.prestar("A-01", "Eva", 50));
        a.devolver("M-03", true);
        Comprobar.igual("vuelve rota", Estado.EN_TALLER, m3.getEstado());
        a.prestar("A-01", "Eva", 50);
        Comprobar.igual("quedan los de Omar", 2, a.retrasados(50).size());
        Comprobar.lanza("devolver lo no prestado", IllegalStateException.class, () -> a.devolver("M-03", false));
    }
}
