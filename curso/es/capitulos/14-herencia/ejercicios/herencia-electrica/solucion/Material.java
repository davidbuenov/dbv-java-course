public class Material {
    private final String codigo;
    private boolean prestado = false;

    public Material(String codigo) {
        this.codigo = codigo;
    }

    public boolean estaLibre() {
        return !prestado;
    }

    public void prestar() {
        prestado = true;
    }

    public void devolver() {
        prestado = false;
    }

    @Override
    public String toString() {
        return codigo;
    }
}
