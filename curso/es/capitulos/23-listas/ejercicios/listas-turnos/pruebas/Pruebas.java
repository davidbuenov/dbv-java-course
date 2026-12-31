public class Pruebas {
    public static void main(String[] args) {
        ListaEspera l = new ListaEspera();
        Comprobar.igual("nadie", null, l.siguiente());
        Comprobar.igual("Omar", true, l.apuntar("Omar"));
        l.apuntar("Eva");
        l.apuntar("Luis");
        Comprobar.igual("Omar otra vez", false, l.apuntar("Omar"));
        Comprobar.igual("puesto de Luis", 3, l.puesto("Luis"));
        Comprobar.igual("quien no está", 0, l.puesto("Sara"));
        Comprobar.igual("Eva se borra", true, l.borrarse("Eva"));
        Comprobar.igual("ya no estaba", false, l.borrarse("Eva"));
        Comprobar.igual("Luis avanza", 2, l.puesto("Luis"));
        Comprobar.igual("sale Omar", "Omar", l.siguiente());
        Comprobar.igual("sale Luis", "Luis", l.siguiente());
        Comprobar.igual("no queda nadie", null, l.siguiente());
    }
}
