public class MiPrueba {
    public static void main(String[] args) {
        Comprobar.igual("justo en plazo", 0, Multas.multa(30));
        Comprobar.igual("un día tarde", 20, Multas.multa(31));
        Comprobar.igual("justo en el tope", 1000, Multas.multa(80));
        Comprobar.lanza("negativos", IllegalArgumentException.class, () -> Multas.multa(-1));
    }
}
