import java.util.List;

public class Informe {
    public static String tabla(List<Material> materiales) {
        StringBuilder sb = new StringBuilder();
        double total = 0;
        for (Material m : materiales) {
            sb.append(String.format("%-6s%-12s%6.1f\n", m.codigo(), m.nombre(), m.peso()));
            total += m.peso();
        }
        sb.append(String.format("Total: %.1f kg", total));
        return sb.toString();
    }
}
