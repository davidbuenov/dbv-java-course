public class Pruebas {
    public static void main(String[] args) {
        Aviso retraso = new AvisoRetraso("Omar", "S-07", 12);
        Aviso recogida = new AvisoRecogida("Eva", "M-02");
        Comprobar.igual("retraso", "Para Omar: devuelve S-07, llevas 12 días de retraso", retraso.texto());
        Comprobar.igual("recogida", "Para Eva: ya puedes recoger M-02", recogida.texto());
        Comprobar.cierto("solo el retraso puede ser urgente", retraso instanceof Urgente && !(recogida instanceof Urgente));
        Comprobar.igual("14 días", false, new AvisoRetraso("Omar", "S-07", 14).esUrgente());
        Comprobar.igual("15 días", true, new AvisoRetraso("Omar", "S-07", 15).esUrgente());
    }
}
