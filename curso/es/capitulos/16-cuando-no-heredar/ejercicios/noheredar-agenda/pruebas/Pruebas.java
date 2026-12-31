public class Pruebas {
    public static void main(String[] args) {
        Object cosa = new Agenda();
        Comprobar.cierto("la agenda ya no es una lista", !(cosa instanceof java.util.List));
        Agenda a = new Agenda();
        a.apuntar("dentista");
        a.apuntar("taller");
        Comprobar.igual("cabe la tercera", true, a.apuntar("cine"));
        Comprobar.igual("la cuarta no", false, a.apuntar("cena"));
        Comprobar.igual("tacha el cine", true, a.tachar("cine"));
        Comprobar.igual("no estaba", false, a.tachar("cine"));
        Comprobar.igual("quedan dos", 2, a.cuantas());
        a.citas().add("colada");
        Comprobar.igual("la copia no afecta", 2, a.cuantas());
    }
}
