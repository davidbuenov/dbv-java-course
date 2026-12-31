public class Codigos {
    public static String normalizar(String texto) {
        if (texto.isBlank()) {
            throw new IllegalArgumentException("Código vacío");
        }
        return texto.strip().toUpperCase();
    }
}
