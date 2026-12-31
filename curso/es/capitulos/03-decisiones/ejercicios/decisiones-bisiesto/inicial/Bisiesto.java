import java.util.Scanner;

public class Bisiesto {
    public static void main(String[] args) {
        Scanner teclado = new Scanner(System.in);
        int anio = teclado.nextInt();
        boolean esBisiesto = false; // TODO
        System.out.println(esBisiesto ? "Bisiesto" : "Normal");
    }
}
