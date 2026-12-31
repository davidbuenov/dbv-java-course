public class Cronometro implements Reiniciable {
    private int segundos = 0;
    private int vueltas = 0;

    public void tic() {
        segundos++;
    }

    public void vuelta() {
        vueltas++;
    }

    public int getSegundos() {
        return segundos;
    }

    public int getVueltas() {
        return vueltas;
    }

    @Override
    public void reiniciar() {
        segundos = 0;
        vueltas = 0;
    }
}
