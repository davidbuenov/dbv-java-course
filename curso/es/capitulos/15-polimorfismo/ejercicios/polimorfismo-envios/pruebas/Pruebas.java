public class Pruebas {
    public static void main(String[] args) {
        Furgoneta f = new Furgoneta();
        Comprobar.igual("vacía", 0, f.costeTotal());
        Comprobar.cierto("vacía no tiene más caro", f.masCaro() == null);
        Paquete urgente = new PaqueteUrgente(1000);
        f.cargar(new Paquete(1000));
        f.cargar(urgente);
        f.cargar(new PaqueteFragil(1000));
        Comprobar.igual("normal", 400, new Paquete(1000).coste());
        Comprobar.igual("frágil", 650, new PaqueteFragil(1000).coste());
        Comprobar.igual("urgente", 800, urgente.coste());
        Comprobar.igual("total", 1850, f.costeTotal());
        Comprobar.cierto("el más caro es el urgente", f.masCaro() == urgente);
    }
}
