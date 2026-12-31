public class Tienda {
    public static Descuento porcentaje(int p) {
        return precio -> precio - precio * p / 100;
    }

    public static Descuento fijo(int c) {
        return precio -> Math.max(0, precio - c);
    }

    public static Descuento encadenar(Descuento a, Descuento b) {
        return precio -> b.aplicar(a.aplicar(precio));
    }

    public static Descuento mejor(Descuento a, Descuento b) {
        return precio -> Math.min(a.aplicar(precio), b.aplicar(precio));
    }
}
