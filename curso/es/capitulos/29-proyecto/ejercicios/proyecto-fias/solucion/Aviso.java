import java.util.List;

public class Aviso {
    public static String texto(List<Prestamo> prestamos, int hoy) {
        StringBuilder sb = new StringBuilder();
        for (Prestamo p : prestamos) {
            int dias = p.retraso(hoy);
            if (dias > 0) {
                sb.append(p.persona() + ": " + p.codigo() + " (" + dias + (dias == 1 ? " día)\n" : " días)\n"));
            }
        }
        return sb.isEmpty() ? "Todo en orden" : sb.toString().strip();
    }
}
