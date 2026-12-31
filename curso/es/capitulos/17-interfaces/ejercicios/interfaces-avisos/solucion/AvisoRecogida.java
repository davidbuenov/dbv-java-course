public class AvisoRecogida extends Aviso {
    private final String codigo;

    public AvisoRecogida(String destinatario, String codigo) {
        super(destinatario);
        this.codigo = codigo;
    }

    @Override
    public String cuerpo() {
        return "ya puedes recoger " + codigo;
    }
}
