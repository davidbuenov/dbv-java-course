public record Gasto(String concepto, Categoria categoria, int centimos) {
    public boolean esCaro() {
        return false; // TODO
    }
}
