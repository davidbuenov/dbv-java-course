public class Comic extends Publicacion {
    private static final int ANIOS_PARA_ANTIGUO = 25;

    private final String dibujante;

    public Comic(String titulo, int anio, String dibujante) {
        super(titulo, anio);
        this.dibujante = dibujante;
    }

    public boolean esAntiguo(int actual) {
        return actual - getAnio() > ANIOS_PARA_ANTIGUO;
    }

    @Override
    public String toString() {
        return super.toString() + ", dibujos de " + dibujante;
    }
}
