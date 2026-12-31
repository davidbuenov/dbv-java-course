public class Pruebas {
    public static void main(String[] args) {
        Comprobar.igual("cinco en dos", "[[Ana, Eva, Sara], [Luis, Omar]]", "" + Turnos.repartir(java.util.List.of("Ana", "Luis", "Eva", "Omar", "Sara"), 2));
        Comprobar.igual("menos personas que turnos", "[[Ana], [], []]", "" + Turnos.repartir(java.util.List.of("Ana"), 3));
        Comprobar.igual("nadie", "[[], []]", "" + Turnos.repartir(java.util.List.of(), 2));
        Comprobar.igual("un turno", "[[Ana, Eva]]", "" + Turnos.repartir(java.util.List.of("Ana", "Eva"), 1));
    }
}
