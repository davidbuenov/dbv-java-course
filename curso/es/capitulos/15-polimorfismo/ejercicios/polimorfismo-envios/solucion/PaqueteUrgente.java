public class PaqueteUrgente extends Paquete {
    public PaqueteUrgente(int gramos) {
        super(gramos);
    }

    @Override
    public int coste() {
        return super.coste() * 2;
    }
}
