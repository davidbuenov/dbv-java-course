public class Pruebas {
    public static void main(String[] args) {
        Cronometro c = new Cronometro();
        c.tic();
        c.tic();
        Comprobar.igual("dos segundos", 2, c.getSegundos());
        c.reiniciar();
        Comprobar.igual("a cero", 0, c.getSegundos());
    }
}
