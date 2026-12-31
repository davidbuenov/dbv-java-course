public class Pruebas {
    public static void main(String[] args) {
        Comprobar.igual("Banana", 3, Letras.distintas("Banana"));
        Comprobar.igual("con signos", 4, Letras.distintas("¡Hola, 1 2 1!"));
        Comprobar.igual("vacío", 0, Letras.distintas(""));
        Comprobar.igual("repetida en Banana", 'a', Letras.repetida("Banana"));
        Comprobar.igual("mayúscula y minúscula", 'e', Letras.repetida("Este"));
        Comprobar.igual("ninguna", ' ', Letras.repetida("sol y mar"));
        Comprobar.igual("los espacios no cuentan", ' ', Letras.repetida("a b c"));
    }
}
