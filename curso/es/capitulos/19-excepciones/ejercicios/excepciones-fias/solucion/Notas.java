public class Notas {
    public static double media(String[] textos) {
        double suma = 0;
        for (String t : textos) {
            suma += Double.parseDouble(t);
        }
        return suma / textos.length;
    }
}
