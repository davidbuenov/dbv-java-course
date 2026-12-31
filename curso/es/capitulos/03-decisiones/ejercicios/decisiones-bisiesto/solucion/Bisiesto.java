import java.util.Scanner;

public class Bisiesto {
    public static void main(String[] args) {
        Scanner teclado = new Scanner(System.in);
        int anio = teclado.nextInt();
        boolean esBisiesto = anio % 400 == 0 || (anio % 4 == 0 && anio % 100 != 0);
        System.out.println(esBisiesto ? "Bisiesto" : "Normal");
    }
}
