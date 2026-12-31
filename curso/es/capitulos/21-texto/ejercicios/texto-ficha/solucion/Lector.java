public class Lector {
    private static final int CAMPOS = 3;

    public static Material leer(String linea) {
        String[] campos = linea.split(";", -1);
        if (campos.length != CAMPOS) {
            throw new IllegalArgumentException("Se esperaban 3 campos: " + linea);
        }
        return new Material(campos[0].strip(), campos[1].strip(), leerPeso(campos[2], linea));
    }

    private static double leerPeso(String texto, String linea) {
        try {
            return Double.parseDouble(texto.strip());
        } catch (NumberFormatException e) {
            throw new IllegalArgumentException("El peso no es un número: " + linea);
        }
    }
}
