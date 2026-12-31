public class Cancion {
    private final String titulo;
    private final int segundos;

    public Cancion(String titulo, int segundos) {
        this.titulo = titulo;
        this.segundos = segundos;
    }

    public String getTitulo() {
        return titulo;
    }

    public int getSegundos() {
        return segundos;
    }
}
