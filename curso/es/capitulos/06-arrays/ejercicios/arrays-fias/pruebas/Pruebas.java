public class Pruebas {
    public static void main(String[] args) {
        Comprobar.igual("día de mayo", 24.5, Tiempo.maxima(new double[] {18.0, 24.5, 21.3}));
        Comprobar.igual("enero en la sierra", -2.5, Tiempo.maxima(new double[] {-7.0, -2.5, -4.1}));
        Comprobar.igual("nitrógeno líquido", -196.0, Tiempo.maxima(new double[] {-196.0, -201.5}));
    }
}
