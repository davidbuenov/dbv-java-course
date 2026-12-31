public class Cancion {
    private String titulo;
    private int segundos;
    private int reproducciones;

    public Cancion(String titulo, int segundos) {
        this.titulo = titulo;
        this.segundos = segundos;
        this.reproducciones = 0;
    }

    public void reproducir() {
        reproducciones++;
    }

    public int getReproducciones() {
        return reproducciones;
    }

    public String duracionEnTexto() {
        int resto = segundos % 60;
        String cero = resto < 10 ? "0" : "";
        return segundos / 60 + ":" + cero + resto;
    }

    public String getTitulo() {
        return titulo;
    }
}
