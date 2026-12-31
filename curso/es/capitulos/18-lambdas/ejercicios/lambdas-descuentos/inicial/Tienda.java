public class Tienda {
    public static Descuento porcentaje(int p) {
        return precio -> precio; // TODO
    }

    public static Descuento fijo(int c) {
        return precio -> precio; // TODO
    }

    public static Descuento encadenar(Descuento a, Descuento b) {
        return precio -> precio; // TODO
    }

    public static Descuento mejor(Descuento a, Descuento b) {
        return precio -> precio; // TODO
    }
}
