public class Entrada {
    // Gratis para menores de 6; de 6 a 17, 5 €; desde 18, 8 €
    static int precio(int edad) {
        if (edad < 6) {
            return 0;
        } else if (edad < 18) {
            return 5;
        }
        return 8;
    }
}
