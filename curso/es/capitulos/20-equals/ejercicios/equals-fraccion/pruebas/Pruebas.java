public class Pruebas {
    public static void main(String[] args) {
        Fraccion medio = new Fraccion(1, 2);
        Comprobar.igual("1/2 y 2/4", true, medio.equals(new Fraccion(2, 4)));
        Comprobar.igual("mismo hashCode", medio.hashCode(), new Fraccion(2, 4).hashCode());
        Comprobar.igual("1/2 y 2/3", false, medio.equals(new Fraccion(2, 3)));
        Comprobar.igual("1/2 y 1/3", false, medio.equals(new Fraccion(1, 3)));
        Comprobar.igual("0/5 y 0/9", true, new Fraccion(0, 5).equals(new Fraccion(0, 9)));
        Comprobar.igual("-2/4 y -1/2", true, new Fraccion(-2, 4).equals(new Fraccion(-1, 2)));
        Comprobar.igual("con null", false, medio.equals(null));
        Comprobar.lanza("denominador 0", IllegalArgumentException.class, () -> new Fraccion(1, 0));
        Comprobar.lanza("denominador negativo", IllegalArgumentException.class, () -> new Fraccion(1, -2));
    }
}
