public class Socio {
    private static final int PRIMERO = 1000;
    private static int creados = 0;

    private final int numero;
    private final String nombre;

    public Socio(String nombre) {
        this.nombre = nombre;
        this.numero = PRIMERO + creados;
        creados++;
    }

    public int getNumero() {
        return numero;
    }

    public String getNombre() {
        return nombre;
    }

    public static int total() {
        return creados;
    }
}
