public class Pruebas {
    public static void main(String[] args) {
        Comprobar.igual("al empezar", 0, Socio.total());
        Socio lola = new Socio("Lola");
        Socio omar = new Socio("Omar");
        Comprobar.igual("el primero", 1000, lola.getNumero());
        Comprobar.igual("el segundo", 1001, omar.getNumero());
        Comprobar.igual("nombre", "Lola", lola.getNombre());
        Comprobar.igual("total", 2, Socio.total());
    }
}
