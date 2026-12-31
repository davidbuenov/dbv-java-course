public class Pruebas {
    public static void main(String[] args) {
        Comprobar.igual("tras el verde", Semaforo.Color.AMBAR, Semaforo.siguiente(Semaforo.Color.VERDE));
        Comprobar.igual("tras el ámbar", Semaforo.Color.ROJO, Semaforo.siguiente(Semaforo.Color.AMBAR));
    }
}
