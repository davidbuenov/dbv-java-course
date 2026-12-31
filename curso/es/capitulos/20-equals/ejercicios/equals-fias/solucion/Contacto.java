public class Contacto {
    private final String nombre;
    private final String correo;

    public Contacto(String nombre, String correo) {
        this.nombre = nombre;
        this.correo = correo;
    }
    @Override
    public boolean equals(Object otro) {
        return otro instanceof Contacto c && correo.equalsIgnoreCase(c.correo);
    }
    @Override
    public int hashCode() {
        return correo.toLowerCase().hashCode();
    }
}
