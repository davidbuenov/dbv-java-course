public class Pruebas {
    public static void main(String[] args) {
        Comprobar.igual("8 y 6.5", 7.25, Notas.media(new String[] {"8", "6.5"}));
        Comprobar.lanza("«ocho» no es un número", NumberFormatException.class, () -> Notas.media(new String[] {"8", "ocho"}));
    }
}
