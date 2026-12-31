import java.util.List;

public class Medidor {
    public static double areaTotal(List<Figura> figuras) {
        double total = 0;
        for (Figura f : figuras) {
            if (f instanceof Cuadrado c) {
                total += c.getLado() * c.getLado();
            } else if (f instanceof Circulo c) {
                total += Math.PI * c.getRadio() * c.getRadio();
            }
        }
        return total;
    }
}
