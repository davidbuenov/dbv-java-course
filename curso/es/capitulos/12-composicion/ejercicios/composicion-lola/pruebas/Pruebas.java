public class Pruebas {
    public static void main(String[] args) {
        Almacen a = new Almacen();
        a.guardar(new Material("S-01", "silla"));
        a.guardar(new Material("M-01", "muleta"));
        a.guardar(new Material("S-02", "silla"));
        Material primera = a.prestar("silla");
        Comprobar.cierto("presta una silla", primera != null);
        Comprobar.igual("la primera silla", "S-01", primera.getCodigo());
        Comprobar.igual("queda prestada", false, primera.estaLibre());
        Material segunda = a.prestar("silla");
        Comprobar.cierto("presta otra", segunda != null);
        Comprobar.igual("la segunda silla", "S-02", segunda.getCodigo());
        Comprobar.cierto("no quedan sillas", a.prestar("silla") == null);
        Comprobar.igual("vuelve S-01", true, a.devolver("S-01"));
        Comprobar.igual("ya estaba devuelta", false, a.devolver("S-01"));
        Comprobar.igual("no existe", false, a.devolver("X-99"));
        Comprobar.cierto("vuelve a haber silla", a.prestar("silla") != null);
    }
}
