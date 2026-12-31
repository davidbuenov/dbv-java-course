public class Pruebas {
    public static void main(String[] args) {
        Marcador m = new Marcador();
        m.sumar(2);
        m.sumar(3);
        Comprobar.igual("una canasta de 2 y un triple", 5, m.getPuntos());
    }
}
