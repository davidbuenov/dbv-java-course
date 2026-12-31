public class Contrasenas {
    private static final int MINIMO = 8;

    public static boolean valida(String texto) {
        return texto != null && texto.length() >= MINIMO && tieneLoQueHaceFalta(texto);
    }

    private static boolean tieneLoQueHaceFalta(String texto) {
        boolean cifra = false;
        boolean letra = false;
        boolean espacio = false;
        for (char c : texto.toCharArray()) {
            cifra = cifra || Character.isDigit(c);
            letra = letra || Character.isLetter(c);
            espacio = espacio || Character.isWhitespace(c);
        }
        return cifra && letra && !espacio;
    }
}
