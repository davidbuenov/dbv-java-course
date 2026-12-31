public class Multas {
    private static final int PLAZO = 30;
    private static final int POR_DIA = 20;
    private static final int TOPE = 1000;

    public static int multa(int dias) {
        if (dias < 0) {
            throw new IllegalArgumentException("Días negativos: " + dias);
        }
        int multa = 0;
        if (dias == PLAZO) {
            multa = POR_DIA;
        } else if (dias > PLAZO) {
            multa = Math.min(TOPE, (dias - PLAZO) * POR_DIA);
        }
        return multa;
    }
}
