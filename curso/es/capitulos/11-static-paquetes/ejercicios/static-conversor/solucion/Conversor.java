public class Conversor {
    public static final double KM_POR_MILLA = 1.609344;
    public static final double KM_POR_HORA_A_PIE = 5;
    public static final int MINUTOS_POR_HORA = 60;

    public static double millasAKm(double millas) {
        return millas * KM_POR_MILLA;
    }

    public static double kmAMillas(double km) {
        return km / KM_POR_MILLA;
    }

    public static int minutosAPie(double km) {
        return (int) Math.round(km / KM_POR_HORA_A_PIE * MINUTOS_POR_HORA);
    }
}
