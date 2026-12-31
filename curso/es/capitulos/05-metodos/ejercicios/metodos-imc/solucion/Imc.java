public class Imc {
    static double calcular(double peso, double altura) {
        return peso / (altura * altura);
    }

    static String clasificar(double imc) {
        String clase = "Alto";
        if (imc < 18.5) {
            clase = "Bajo";
        } else if (imc < 25) {
            clase = "Normal";
        }
        return clase;
    }

    static String clasificar(double peso, double altura) {
        return clasificar(calcular(peso, altura));
    }
}
