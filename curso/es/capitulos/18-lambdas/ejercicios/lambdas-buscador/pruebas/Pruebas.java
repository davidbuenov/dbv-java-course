import java.util.List;

public class Pruebas {
    public static void main(String[] args) {
        List<String> l = List.of("sol", "luna", "estrella", "luz");
        Comprobar.igual("empiezan por l", 2, Buscador.cuantos(l, s -> s.startsWith("l")));
        Comprobar.igual("la primera larga", "luna", Buscador.primero(l, s -> s.length() > 3));
        Comprobar.igual("ninguna", null, Buscador.primero(l, s -> s.isEmpty()));
        Comprobar.igual("todas con letras", true, Buscador.todos(l, s -> s.length() > 0));
        Comprobar.igual("no todas cortas", false, Buscador.todos(l, s -> s.length() < 5));
        Comprobar.igual("lista vacía", true, Buscador.todos(List.of(), s -> false));
    }
}
