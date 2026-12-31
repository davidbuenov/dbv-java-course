public class MiPrueba {
    public static void main(String[] args) {
        Almacen a = new Almacen();
        Material muleta = new Material("M-03", "muleta");
        a.guardar(new Material("S-07", "silla"));
        a.guardar(new Material("M-02", "muleta"));
        a.guardar(muleta);
        a.prestar("S-07", "Omar", 10);
        a.prestar("M-02", "Omar", 10);
        Comprobar.lanza("el tercero no", IllegalStateException.class, () -> a.prestar("M-03", "Omar", 10));
        Comprobar.igual("la muleta sigue libre", Estado.LIBRE, muleta.getEstado());
    }
}
