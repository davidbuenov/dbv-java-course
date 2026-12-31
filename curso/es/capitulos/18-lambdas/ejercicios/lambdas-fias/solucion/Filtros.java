import java.util.function.Predicate;

public class Filtros {
    public static Predicate<Integer> entre(int min, int max) {
        return n -> n >= min && n <= max;
    }
}
