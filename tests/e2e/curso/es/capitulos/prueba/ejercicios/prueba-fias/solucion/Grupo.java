public class Grupo {
    static int precio(int personas) {
        if (personas >= 10) {
            return personas * 9;
        }
        return personas * 12;
    }
}
