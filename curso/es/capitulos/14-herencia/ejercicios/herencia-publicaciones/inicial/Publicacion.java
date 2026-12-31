public class Publicacion {
    private final String titulo;
    private final int anio;

    public Publicacion(String titulo, int anio) {
        this.titulo = titulo;
        this.anio = anio;
    }

    public int getAnio() {
        return anio;
    }

    @Override
    public String toString() {
        return titulo + " (" + anio + ")";
    }
}
