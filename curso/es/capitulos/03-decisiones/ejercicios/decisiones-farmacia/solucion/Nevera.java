import java.util.Scanner;

public class Nevera {
    public static void main(String[] args) {
        Scanner teclado = new Scanner(System.in);
        double grados = teclado.nextDouble();
        if (grados < 2) {
            System.out.println("Demasiado fría");
        } else if (grados <= 8) {
            System.out.println("Correcta");
        } else {
            System.out.println("Demasiado caliente");
        }
    }
}
