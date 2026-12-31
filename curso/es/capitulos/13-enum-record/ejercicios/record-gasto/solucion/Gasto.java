public record Gasto(String concepto, Categoria categoria, int centimos) {
    private static final int LIMITE = 5000;

    public boolean esCaro() {
        return centimos > LIMITE;
    }
}
