public class Material {
    private final String codigo;
    private final String nombre;
    private Estado estado = Estado.LIBRE;

    public Material(String codigo, String nombre) {
        this.codigo = codigo;
        this.nombre = nombre;
    }

    public void prestar() {
        exigir(Estado.LIBRE);
        estado = Estado.PRESTADO;
    }

    public void devolver(boolean roto) {
        exigir(Estado.PRESTADO);
        estado = roto ? Estado.EN_TALLER : Estado.LIBRE;
    }

    public void reparar() {
        exigir(Estado.EN_TALLER);
        estado = Estado.LIBRE;
    }

    public String getCodigo() {
        return codigo;
    }

    public Estado getEstado() {
        return estado;
    }

    @Override
    public String toString() {
        return codigo + " " + nombre + " (" + estado + ")";
    }

    private void exigir(Estado esperado) {
        if (estado != esperado) {
            throw new IllegalStateException(codigo + " está " + estado + " y tendría que estar " + esperado);
        }
    }
}
