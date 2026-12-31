public record Prestamo(String codigo, String persona, int dia) implements Comparable<Prestamo> {
    @Override
    public int compareTo(Prestamo otro) {
        int resultado = Integer.compare(dia, otro.dia);
        if (resultado == 0) {
            resultado = codigo.compareTo(otro.codigo);
        }
        return resultado;
    }
}
