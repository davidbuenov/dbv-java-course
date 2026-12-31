public class Pruebas {
    public static void main(String[] args) {
        Equipo e = new Equipo();
        e.fichar("Ana");
        e.getNombres().add("Intruso");
        Comprobar.igual("nadie entra por la puerta de atrás", 1, e.getNombres().size());
        Comprobar.igual("sigue estando Ana", true, e.getNombres().contains("Ana"));
    }
}
