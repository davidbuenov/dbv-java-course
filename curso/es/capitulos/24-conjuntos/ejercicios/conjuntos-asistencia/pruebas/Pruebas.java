import java.util.List;
import java.util.Set;

public class Pruebas {
    public static void main(String[] args) {
        Asistencia a = new Asistencia();
        Comprobar.igual("sin sesiones", Set.of(), a.siempre());
        a.sesion(List.of("Omar", "Eva", "Luis", "Eva"));
        a.sesion(List.of("Sara", "Eva", "Omar"));
        Comprobar.igual("alguna vez, en orden", "[Eva, Luis, Omar, Sara]", a.alguna().toString());
        Comprobar.igual("siempre", Set.of("Eva", "Omar"), a.siempre());
        a.alguna().clear();
        a.siempre().clear();
        Comprobar.igual("devuelve copias", 4, a.alguna().size());
        a.sesion(List.of("Luis"));
        Comprobar.igual("nadie ha venido siempre", Set.of(), a.siempre());
        a.sesion(List.of("Eva"));
        Comprobar.igual("y ya no se recupera", Set.of(), a.siempre());
    }
}
