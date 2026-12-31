public class Pruebas {
    public static void main(String[] args) {
        var notas = Filtros.entre(0, 10);
        var tallas = Filtros.entre(36, 46);
        Comprobar.igual("el mínimo entra", true, notas.test(0));
        Comprobar.igual("el máximo entra", true, notas.test(10));
        Comprobar.igual("uno por debajo", false, notas.test(-1));
        Comprobar.igual("uno por encima", false, notas.test(11));
        Comprobar.igual("cada uno recuerda sus límites", false, tallas.test(10));
    }
}
