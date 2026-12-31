public class Notas {
    public static double media(String[] textos) {
        double suma = 0;
        for (String t : textos) {
            try {
                suma += Double.parseDouble(t);
            } catch (NumberFormatException e) {
                // no pasa nada
            }
        }
        return suma / textos.length;
    }
}
