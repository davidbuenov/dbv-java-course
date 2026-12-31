public class Pruebas {
    public static void main(String[] args) {
        Ascensor a = new Ascensor(5);
        Comprobar.igual("empieza en la 0", 0, a.getPlanta());
        a.bajar();
        Comprobar.igual("no baja de la 0", 0, a.getPlanta());
        a.subir();
        a.subir();
        Comprobar.igual("dos arriba", 2, a.getPlanta());
        Comprobar.igual("va a la última", true, a.irA(4));
        a.subir();
        Comprobar.igual("no pasa de la última", 4, a.getPlanta());
        Comprobar.igual("la 5 no existe", false, a.irA(5));
        Comprobar.igual("ni la -1", false, a.irA(-1));
        Comprobar.igual("no se ha movido", 4, a.getPlanta());
    }
}
