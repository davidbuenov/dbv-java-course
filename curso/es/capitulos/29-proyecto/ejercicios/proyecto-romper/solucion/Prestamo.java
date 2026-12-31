public record Prestamo(String codigo, String persona, int dia) {
    public static final int PLAZO = 30;

    public int retraso(int hoy) {
        return Math.max(0, hoy - dia - PLAZO);
    }
}
