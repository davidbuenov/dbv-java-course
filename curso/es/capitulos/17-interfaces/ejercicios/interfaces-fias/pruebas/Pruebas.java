public class Pruebas {
    public static void main(String[] args) {
        Cronometro c = new Cronometro();
        c.tic();
        c.vuelta();
        c.reiniciar();
        Comprobar.igual("segundos a cero", 0, c.getSegundos());
        Comprobar.igual("vueltas a cero", 0, c.getVueltas());
    }
}
