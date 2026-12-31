public class Pruebas {
    public static void main(String[] args) {
        Cancion una = new Cancion("Lluvia", 185);
        Cancion otra = new Cancion("Siesta", 60);
        Comprobar.igual("recién creada", 0, una.getReproducciones());
        una.reproducir();
        una.reproducir();
        Comprobar.igual("tras dos veces", 2, una.getReproducciones());
        Comprobar.igual("la otra no cambia", 0, otra.getReproducciones());
        Comprobar.igual("título", "Lluvia", una.getTitulo());
        Comprobar.igual("185 segundos", "3:05", una.duracionEnTexto());
        Comprobar.igual("60 segundos", "1:00", otra.duracionEnTexto());
        Comprobar.igual("130 segundos", "2:10", new Cancion("Eco", 130).duracionEnTexto());
    }
}
