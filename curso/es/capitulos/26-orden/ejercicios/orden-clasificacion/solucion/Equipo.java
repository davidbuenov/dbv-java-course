public record Equipo(String nombre, int puntos, int aFavor, int enContra) {
    public int diferencia() {
        return aFavor - enContra;
    }
}
