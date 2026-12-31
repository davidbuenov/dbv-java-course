public class Semaforo {
    public enum Color { VERDE, AMBAR, ROJO }

    public static Color siguiente(Color actual) {
        Color[] colores = Color.values();
        return colores[(actual.ordinal() + 1) % colores.length];
    }
}
