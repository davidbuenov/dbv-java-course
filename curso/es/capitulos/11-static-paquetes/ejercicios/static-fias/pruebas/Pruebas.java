public class Pruebas {
    public static void main(String[] args) {
        Marcador locales = new Marcador();
        Marcador visitantes = new Marcador();
        locales.sumar(2);
        visitantes.sumar(3);
        Comprobar.igual("locales", 2, locales.getPuntos());
        Comprobar.igual("visitantes", 3, visitantes.getPuntos());
    }
}
