public class SaldoInsuficienteException extends RuntimeException {
    public SaldoInsuficienteException(int faltan) {
        super("Faltan " + faltan + " céntimos");
    }
}
