public class MiPrueba {
    public static void main(String[] args) {
        Comprobar.igual("dentro de plazo", 0, Multas.multa(10));
        Comprobar.igual("cinco días tarde", 100, Multas.multa(35));
        // Una comprobación por cada frase del encargo
    }
}
