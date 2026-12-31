import java.util.ArrayList;
import java.util.List;

public class Agenda extends ArrayList<String> {
    public boolean apuntar(String cita) {
        boolean cabe = size() < 3;
        if (cabe) {
            add(cita);
        }
        return cabe;
    }

    public boolean tachar(String cita) {
        return false; // TODO
    }

    public int cuantas() {
        return size();
    }

    public List<String> citas() {
        return this; // TODO
    }
}
