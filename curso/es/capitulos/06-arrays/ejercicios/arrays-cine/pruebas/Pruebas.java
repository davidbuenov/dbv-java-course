public class Pruebas {
    public static void main(String[] args) {
        boolean[][] sala = {{true, false, false}, {true, true, false, true}};
        Comprobar.igual("libres en la sala", 3, Sala.libres(sala));
        Comprobar.igual("dos juntas al final", true, Sala.hayDosJuntas(sala[0]));
        Comprobar.igual("una suelta", false, Sala.hayDosJuntas(sala[1]));
        Comprobar.igual("libre, ocupada, libre", false, Sala.hayDosJuntas(new boolean[] {false, true, false}));
        Comprobar.igual("una sola butaca", false, Sala.hayDosJuntas(new boolean[] {false}));
        Comprobar.igual("fila vacía", false, Sala.hayDosJuntas(new boolean[0]));
    }
}
