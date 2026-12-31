import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.TreeMap;
import java.util.TreeSet;

public class Palabras {
    public static Map<String, Integer> frecuencias(String texto) {
        Map<String, Integer> veces = new TreeMap<>();
        for (String p : trocear(texto)) {
            veces.put(p, veces.getOrDefault(p, 0) + 1);
        }
        return veces;
    }

    public static Map<Character, Set<String>> porInicial(String texto) {
        Map<Character, Set<String>> grupos = new TreeMap<>();
        for (String p : trocear(texto)) {
            char inicial = p.charAt(0);
            if (!grupos.containsKey(inicial)) {
                grupos.put(inicial, new TreeSet<>());
            }
            grupos.get(inicial).add(p);
        }
        return grupos;
    }

    private static List<String> trocear(String texto) {
        List<String> palabras = new ArrayList<>();
        for (String p : texto.toLowerCase().split("[^\\p{L}]+")) {
            if (!p.isEmpty()) {
                palabras.add(p);
            }
        }
        return palabras;
    }
}
