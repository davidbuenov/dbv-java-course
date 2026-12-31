public class Pruebas {
    public static void main(String[] args) {
        Comprobar.igual("10 millas", 16.09344, Conversor.millasAKm(10));
        Comprobar.igual("16.09344 km", 10.0, Conversor.kmAMillas(16.09344));
        Comprobar.igual("5 km a pie", 60, Conversor.minutosAPie(5));
        Comprobar.igual("1.7 km a pie", 20, Conversor.minutosAPie(1.7));
        Comprobar.igual("0 km", 0, Conversor.minutosAPie(0));
    }
}
