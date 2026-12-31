import java.util.List;

public class Pruebas {
    static class Triangulo extends Figura {
        @Override
        public double area() {
            return 6;
        }
    }

    public static void main(String[] args) {
        Comprobar.igual("un cuadrado de lado 3", 9.0, Medidor.areaTotal(List.of(new Cuadrado(3))));
        Comprobar.igual("un círculo de radio 1", Math.PI, Medidor.areaTotal(List.of(new Circulo(1))));
        Comprobar.igual("con una figura nueva", 15.0, Medidor.areaTotal(List.of(new Cuadrado(3), new Triangulo())));
        Comprobar.igual("ninguna", 0.0, Medidor.areaTotal(List.of()));
    }
}
