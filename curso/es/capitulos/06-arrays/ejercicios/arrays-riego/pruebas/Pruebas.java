public class Pruebas {
    public static void main(String[] args) {
        int[] plantas = {80, 30, 45, 12};
        Comprobar.igual("secas por debajo de 40", 2, Huerto.secas(plantas, 40));
        Comprobar.igual("secas por debajo de 30: la de 30 no cuenta", 1, Huerto.secas(plantas, 30));
        Comprobar.igual("secas en un huerto vacío", 0, Huerto.secas(new int[0], 40));
        Comprobar.igual("la primera seca", 1, Huerto.primeraSeca(plantas, 40));
        Comprobar.igual("ninguna seca", -1, Huerto.primeraSeca(plantas, 5));
        Huerto.regar(plantas, 25);
        Comprobar.igual("después de regar", new int[] {100, 55, 70, 37}, plantas);
    }
}
