public class Pruebas {
    public static void main(String[] args) {
        Comprobar.igual("400 ml con vasos de 200", 2, Botella.vasos(400, 200));
        Comprobar.igual("201 ml con vasos de 200", 2, Botella.vasos(201, 200));
        Comprobar.igual("botella de 0 ml", 0, Botella.vasos(0, 200));
        Comprobar.igual("500 ml con vasos de 200", 3, Botella.vasos(500, 200));
    }
}
