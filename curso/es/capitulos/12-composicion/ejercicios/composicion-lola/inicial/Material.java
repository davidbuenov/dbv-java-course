public class Material {
    private final String codigo;
    private final String tipo;
    private boolean prestado = false;

    public Material(String codigo, String tipo) {
        this.codigo = codigo;
        this.tipo = tipo;
    }

    public String getCodigo() {
        return codigo;
    }

    public boolean esDeTipo(String t) {
        return tipo.equals(t);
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
}
