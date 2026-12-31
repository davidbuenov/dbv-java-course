public class Pruebas {
    public static void main(String[] args) {
        Cuenta c = new Cuenta(100);
        c.ingresar(50);
        c.sacar(30);
        Comprobar.igual("100 + 50 - 30", 120, c.getSaldo());
        Comprobar.lanza("sacar de más", SaldoInsuficienteException.class, () -> c.sacar(150));
        Comprobar.igual("el saldo no cambia", 120, c.getSaldo());
        String mensaje = "";
        try {
            c.sacar(150);
        } catch (SaldoInsuficienteException e) {
            mensaje = e.getMessage();
        }
        Comprobar.igual("el mensaje", "Faltan 30 céntimos", mensaje);
        Comprobar.lanza("ingresar 0", IllegalArgumentException.class, () -> c.ingresar(0));
        Comprobar.lanza("sacar -5", IllegalArgumentException.class, () -> c.sacar(-5));
        Comprobar.lanza("abrir con -1", IllegalArgumentException.class, () -> new Cuenta(-1));
        c.sacar(120);
        Comprobar.igual("se puede dejar a cero", 0, c.getSaldo());
    }
}
