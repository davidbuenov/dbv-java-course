public class Pruebas {
    public static void main(String[] args) {
        Comprobar.igual("el 7", true, Primos.esPrimo(7));
        Comprobar.igual("el 9", false, Primos.esPrimo(9));
        Comprobar.igual("el 2", true, Primos.esPrimo(2));
        Comprobar.igual("el 1", false, Primos.esPrimo(1));
        Comprobar.igual("el 0", false, Primos.esPrimo(0));
        Comprobar.igual("el -7", false, Primos.esPrimo(-7));
        Comprobar.igual("primos hasta 10", 4, Primos.cuantosPrimos(10));
        Comprobar.igual("primos hasta 2", 1, Primos.cuantosPrimos(2));
        Comprobar.igual("primos hasta 100", 25, Primos.cuantosPrimos(100));
    }
}
