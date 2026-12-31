import java.util.HashSet;
import java.util.Set;

public class Letras {
    public static int distintas(String texto) {
        Set<Character> letras = new HashSet<>();
        for (char c : texto.toLowerCase().toCharArray()) {
            if (Character.isLetter(c)) {
                letras.add(c);
            }
        }
        return letras.size();
    }

    public static char repetida(String texto) {
        Set<Character> vistas = new HashSet<>();
        char repetida = ' ';
        for (char c : texto.toLowerCase().toCharArray()) {
            if (repetida == ' ' && Character.isLetter(c) && !vistas.add(c)) {
                repetida = c;
            }
        }
        return repetida;
    }
}
