public class Pruebas {
    static class TarifaNoche implements Tarifa {
        @Override
        public int coste(int minutos) {
            return minutos / 2;
        }
    }

    public static void main(String[] args) {
        Parking p = new Parking(new TarifaPorMinuto(3));
        Comprobar.igual("60 minutos a 3", 180, p.salir(60));
        p.cambiarTarifa(new TarifaPlana(500));
        Comprobar.igual("plana, 10 minutos", 500, p.salir(10));
        Comprobar.igual("plana, 0 minutos", 0, p.salir(0));
        p.cambiarTarifa(new TarifaNoche());
        Comprobar.igual("una tarifa que no conocías", 50, p.salir(100));
        Comprobar.igual("recaudado", 730, p.recaudado());
    }
}
