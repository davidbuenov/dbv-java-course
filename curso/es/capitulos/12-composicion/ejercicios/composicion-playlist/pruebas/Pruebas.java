public class Pruebas {
    public static void main(String[] args) {
        ListaReproduccion l = new ListaReproduccion();
        Comprobar.igual("vacía dura", 0, l.duracionTotal());
        Comprobar.cierto("vacía no tiene más larga", l.masLarga() == null);
        Comprobar.igual("entra Lluvia", true, l.anadir(new Cancion("Lluvia", 185)));
        Comprobar.igual("entra Siesta", true, l.anadir(new Cancion("Siesta", 240)));
        Comprobar.igual("otra Lluvia no", false, l.anadir(new Cancion(new String("Lluvia"), 200)));
        Comprobar.igual("duración", 425, l.duracionTotal());
        Comprobar.igual("la más larga", "Siesta", l.masLarga().getTitulo());
    }
}
