public class Pruebas {
    public static void main(String[] args) {
        Testigo testigo = new Testigo();
        Corredora ana = new Corredora();
        Corredora eva = new Corredora();
        Comprobar.igual("al principio no lo tiene", false, ana.tieneTestigo());
        ana.recibir(testigo);
        ana.correr(100);
        ana.pasarA(eva);
        Comprobar.igual("ana ya no lo tiene", false, ana.tieneTestigo());
        Comprobar.igual("eva sí", true, eva.tieneTestigo());
        ana.correr(50);
        eva.correr(100);
        Comprobar.igual("metros del testigo", 200, testigo.getMetros());
        ana.pasarA(eva);
        Comprobar.igual("quien no lo tiene no quita el de la otra", true, eva.tieneTestigo());
    }
}
