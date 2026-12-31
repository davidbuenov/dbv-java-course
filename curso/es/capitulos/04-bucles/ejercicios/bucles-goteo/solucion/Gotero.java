import java.util.Scanner;

public class Gotero {
    public static void main(String[] args) {
        Scanner teclado = new Scanner(System.in);
        int suero = teclado.nextInt();
        int porHora = teclado.nextInt();
        int horas = 0;
        while (suero >= 50) {
            suero -= porHora;
            horas++;
        }
        System.out.println(horas + " horas");
    }
}
