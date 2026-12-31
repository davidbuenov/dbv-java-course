public class Iniciales {
    public static String de(String nombre) {
        StringBuilder sb = new StringBuilder();
        for (String palabra : nombre.strip().split(" +")) {
            sb.append(palabra.charAt(0));
        }
        return sb.toString().toUpperCase();
    }
}
