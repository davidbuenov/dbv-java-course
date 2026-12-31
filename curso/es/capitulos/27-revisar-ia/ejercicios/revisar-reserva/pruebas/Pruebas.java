public class Pruebas {
    public static void main(String[] args) {
        Reservas r = new Reservas();
        Comprobar.igual("Norte está libre", true, r.reservar("Norte", "Omar"));
        Comprobar.igual("Norte ya está ocupada", false, r.reservar("Norte", "Eva"));
        Comprobar.igual("y sigue siendo de Omar", "Omar", r.quien("Norte"));
        r.reservar("Este", "Eva");
        r.reservar("Azul", "Luis");
        Comprobar.igual("en orden alfabético", "[Azul, Este, Norte]", "" + r.ocupadas());
        r.ocupadas().clear();
        Comprobar.igual("era una copia", 3, r.ocupadas().size());
        Comprobar.igual("liberar la ocupada", true, r.liberar("Este"));
        Comprobar.igual("liberar otra vez", false, r.liberar("Este"));
        Comprobar.igual("liberar la que no existe", false, r.liberar("Oeste"));
    }
}
