public class Pruebas {
    public static void main(String[] args) {
        Material silla = new Material("S-07", "silla", 14.5);
        Material muleta = new Material("M-02", "muleta", 0.8);
        Comprobar.igual("dos materiales", "S-07  silla         14.5\nM-02  muleta         0.8\nTotal: 15.3 kg", Informe.tabla(java.util.List.of(silla, muleta)));
        Comprobar.igual("ninguno", "Total: 0.0 kg", Informe.tabla(java.util.List.of()));
    }
}
