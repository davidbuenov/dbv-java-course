import java.util.ArrayList;
import java.util.List;

public class ListaReproduccion {
    private final List<Cancion> canciones = new ArrayList<>();

    public boolean anadir(Cancion c) {
        boolean nueva = !contiene(c.getTitulo());
        if (nueva) {
            canciones.add(c);
        }
        return nueva;
    }

    public int duracionTotal() {
        int total = 0;
        for (Cancion c : canciones) {
            total += c.getSegundos();
        }
        return total;
    }

    public Cancion masLarga() {
        Cancion larga = null;
        for (Cancion c : canciones) {
            if (larga == null || c.getSegundos() > larga.getSegundos()) {
                larga = c;
            }
        }
        return larga;
    }

    private boolean contiene(String titulo) {
        boolean esta = false;
        for (Cancion c : canciones) {
            if (c.getTitulo().equals(titulo)) {
                esta = true;
            }
        }
        return esta;
    }
}
