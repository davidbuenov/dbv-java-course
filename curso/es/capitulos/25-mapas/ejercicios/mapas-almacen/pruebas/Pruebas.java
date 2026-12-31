public class Pruebas {
    public static void main(String[] args) {
        Almacen a = new Almacen();
        Comprobar.igual("vacío", "{}", "" + a.cuantosPorTipo());
        a.guardar(new Material("S-07", "silla"));
        a.guardar(new Material("M-02", "muleta"));
        a.guardar(new Material("S-08", "silla"));
        Comprobar.igual("busca", new Material("S-08", "silla"), a.buscar("S-08"));
        Comprobar.igual("no está", null, a.buscar("X-99"));
        Comprobar.lanza("código repetido", IllegalArgumentException.class, () -> a.guardar(new Material("S-07", "andador")));
        Comprobar.igual("sigue la de antes", new Material("S-07", "silla"), a.buscar("S-07"));
        Comprobar.igual("por tipo", "{muleta=1, silla=2}", "" + a.cuantosPorTipo());
    }
}
