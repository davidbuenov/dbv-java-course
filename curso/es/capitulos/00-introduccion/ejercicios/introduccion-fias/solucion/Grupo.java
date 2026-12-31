public class Grupo {
    // 12 € por persona. A partir de 10 personas, 9 € cada una.
    static int total(int personas) {
        int precio = 12;
        if (personas >= 10) {
            precio = 9;
        }
        return personas * precio;
    }
}
