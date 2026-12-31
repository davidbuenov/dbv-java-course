public class Pruebas {
    public static void main(String[] args) {
        Comprobar.igual("cuatro en dos turnos", "[[Ana, Eva], [Luis, Omar]]", "" + Turnos.repartir(java.util.List.of("Ana", "Luis", "Eva", "Omar"), 2));
    }
}
