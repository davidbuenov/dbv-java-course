public class AvisoRetraso extends Aviso implements Urgente {
    private static final int DIAS_URGENTE = 15;

    private final String codigo;
    private final int dias;

    public AvisoRetraso(String destinatario, String codigo, int dias) {
        super(destinatario);
        this.codigo = codigo;
        this.dias = dias;
    }

    @Override
    public String cuerpo() {
        return "devuelve " + codigo + ", llevas " + dias + " días de retraso";
    }

    @Override
    public boolean esUrgente() {
        return dias >= DIAS_URGENTE;
    }
}
