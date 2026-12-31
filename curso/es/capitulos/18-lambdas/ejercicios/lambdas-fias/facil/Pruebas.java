public class Pruebas {
    public static void main(String[] args) {
        Comprobar.igual("el 5 está entre 1 y 10", true, Filtros.entre(1, 10).test(5));
    }
}
