public class Pruebas {
    public static void main(String[] args) {
        Comprobar.igual("gana Eva", "Eva", Votos.ganador(java.util.List.of("Omar", "Eva", "Eva")));
        Comprobar.igual("gana Omar", "Omar", Votos.ganador(java.util.List.of("Omar", "Eva", "Omar")));
        Comprobar.igual("dos votos ganan a uno", "Eva", Votos.ganador(java.util.List.of("Eva", "Eva", "Omar", "Sara")));
        Comprobar.igual("nadie", null, Votos.ganador(java.util.List.of()));
    }
}
