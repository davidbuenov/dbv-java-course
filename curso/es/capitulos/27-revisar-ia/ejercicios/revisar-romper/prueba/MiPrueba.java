public class MiPrueba {
    public static void main(String[] args) {
        Comprobar.igual("todos en plazo", 0, Prestamos.maximoRetraso(java.util.List.of(5, 3), 30));
    }
}
