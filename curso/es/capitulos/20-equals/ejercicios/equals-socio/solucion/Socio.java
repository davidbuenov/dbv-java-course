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

    @Override
    public boolean equals(Object otro) {
        return otro instanceof Socio s && numero == s.numero;
    }

    @Override
    public int hashCode() {
        return numero;
    }

    @Override
    public String toString() {
        return numero + " " + nombre;
    }
}
