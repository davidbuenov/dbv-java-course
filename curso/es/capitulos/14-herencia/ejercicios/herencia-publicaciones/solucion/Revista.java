public class Revista extends Publicacion {
    private final int numero;

    public Revista(String titulo, int anio, int numero) {
        super(titulo, anio);
        this.numero = numero;
    }

    @Override
    public String toString() {
        return super.toString() + ", n.º " + numero;
    }
}
