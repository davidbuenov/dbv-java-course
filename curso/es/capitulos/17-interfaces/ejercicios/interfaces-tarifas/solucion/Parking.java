public class Parking {
    private Tarifa tarifa;
    private int recaudado = 0;

    public Parking(Tarifa tarifa) {
        this.tarifa = tarifa;
    }

    public void cambiarTarifa(Tarifa nueva) {
        tarifa = nueva;
    }

    public int salir(int minutos) {
        int coste = tarifa.coste(minutos);
        recaudado += coste;
        return coste;
    }

    public int recaudado() {
        return recaudado;
    }
}
