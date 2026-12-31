import java.util.ArrayList;

public class ListaInvitados extends ArrayList<String> {
    @Override
    public boolean add(String nombre) {
        boolean nuevo = !contains(nombre);
        if (nuevo) {
            super.add(nombre);
        }
        return nuevo;
    }
}
