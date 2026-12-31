public class Pruebas {
    public static void main(String[] args) {
        SillaElectrica s = new SillaElectrica("E-01", 35);
        Comprobar.igual("se escribe", "E-01 (35 %)", s.toString());
        Comprobar.igual("con 35 no se presta", false, s.estaLibre());
        s.cargar();
        Comprobar.igual("cargada", true, s.estaLibre());
        s.rodar(10);
        Comprobar.igual("tras 10 km", 60, s.getBateria());
        s.prestar();
        Comprobar.igual("prestada", false, s.estaLibre());
        s.devolver();
        Comprobar.igual("devuelta", true, s.estaLibre());
        s.rodar(100);
        Comprobar.igual("nunca baja de 0", 0, s.getBateria());
        Comprobar.igual("con 50 justo sí", true, new SillaElectrica("E-02", 50).estaLibre());
    }
}
