public class Pruebas {
    public static void main(String[] args) {
        Comprobar.igual("piedra a tijera", true, Jugada.PIEDRA.ganaA(Jugada.TIJERA));
        Comprobar.igual("tijera a piedra", false, Jugada.TIJERA.ganaA(Jugada.PIEDRA));
        Comprobar.igual("tijera a papel", true, Jugada.TIJERA.ganaA(Jugada.PAPEL));
        Comprobar.igual("papel a piedra", true, Jugada.PAPEL.ganaA(Jugada.PIEDRA));
        Comprobar.igual("piedra contra piedra", "empate", Jugada.PIEDRA.contra(Jugada.PIEDRA));
        Comprobar.igual("piedra contra papel", "pierde", Jugada.PIEDRA.contra(Jugada.PAPEL));
        Comprobar.igual("papel contra piedra", "gana", Jugada.PAPEL.contra(Jugada.PIEDRA));
    }
}
