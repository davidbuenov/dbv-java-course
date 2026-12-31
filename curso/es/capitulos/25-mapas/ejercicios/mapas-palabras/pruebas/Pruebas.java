public class Pruebas {
    public static void main(String[] args) {
        String t = "¿Sol o sombra? Sol, siempre sol. ¡Olé!";
        Comprobar.igual("frecuencias", "{o=1, olé=1, siempre=1, sol=3, sombra=1}", "" + Palabras.frecuencias(t));
        Comprobar.igual("por inicial", "{o=[o, olé], s=[siempre, sol, sombra]}", "" + Palabras.porInicial(t));
        Comprobar.igual("sin palabras", "{}", "" + Palabras.frecuencias("... 123"));
    }
}
