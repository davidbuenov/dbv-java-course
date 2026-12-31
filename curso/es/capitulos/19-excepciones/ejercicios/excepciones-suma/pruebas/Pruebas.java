public class Pruebas {
    public static void main(String[] args) {
        Comprobar.igual("todos bien", new Resultado(6, 0), Lecturas.sumar(new String[] {"1", "2", "3"}));
        Comprobar.igual("uno raro en medio", new Resultado(4, 1), Lecturas.sumar(new String[] {"1", "dos", "3"}));
        Comprobar.igual("vacío y decimal", new Resultado(-5, 2), Lecturas.sumar(new String[] {"", "-5", "2.5"}));
        Comprobar.igual("ninguno", new Resultado(0, 0), Lecturas.sumar(new String[] {}));
    }
}
