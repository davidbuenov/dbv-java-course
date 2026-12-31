public class Socio {
    private final int numero;
    private final String nombre;
    private String telefono;

    public Socio(int numero, String nombre, String telefono) {
        this.numero = numero;
        this.nombre = nombre;
        this.telefono = telefono;
    }

    public void setTelefono(String telefono) {
        this.telefono = telefono;
    }

    // TODO: equals, hashCode y toString
}
