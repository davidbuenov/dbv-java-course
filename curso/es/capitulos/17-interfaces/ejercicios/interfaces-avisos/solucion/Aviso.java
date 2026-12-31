public abstract class Aviso {
    private final String destinatario;

    public Aviso(String destinatario) {
        this.destinatario = destinatario;
    }

    public abstract String cuerpo();

    public String texto() {
        return "Para " + destinatario + ": " + cuerpo();
    }
}
