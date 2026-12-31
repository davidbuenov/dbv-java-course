public class Lecturas {
    public static Resultado sumar(String[] textos) {
        int suma = 0;
        int descartados = 0;
        for (String t : textos) {
            try {
                suma += Integer.parseInt(t);
            } catch (NumberFormatException e) {
                descartados++;
            }
        }
        return new Resultado(suma, descartados);
    }
}
