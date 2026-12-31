public class Pruebas {
    public static void main(String[] args) {
        Comprobar.igual("80 kg y 2 m", 20.0, Imc.calcular(80, 2));
        Comprobar.igual("18.4", "Bajo", Imc.clasificar(18.4));
        Comprobar.igual("18.5, el borde", "Normal", Imc.clasificar(18.5));
        Comprobar.igual("24.9", "Normal", Imc.clasificar(24.9));
        Comprobar.igual("25, el borde", "Alto", Imc.clasificar(25.0));
        Comprobar.igual("80 kg y 2 m", "Normal", Imc.clasificar(80, 2));
        Comprobar.igual("120 kg y 2 m", "Alto", Imc.clasificar(120, 2));
    }
}
