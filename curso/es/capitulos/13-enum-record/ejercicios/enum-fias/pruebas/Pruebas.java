public class Pruebas {
    public static void main(String[] args) {
        Comprobar.igual("tras el verde", Semaforo.Color.AMBAR, Semaforo.siguiente(Semaforo.Color.VERDE));
        Comprobar.igual("tras el rojo", Semaforo.Color.VERDE, Semaforo.siguiente(Semaforo.Color.ROJO));
    }
}
