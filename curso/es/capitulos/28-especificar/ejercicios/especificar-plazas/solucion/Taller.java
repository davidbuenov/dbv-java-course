import java.util.ArrayList;
import java.util.List;

public class Taller {
    private final int plazas;
    private final List<String> inscritos = new ArrayList<>();
    private final List<String> espera = new ArrayList<>();

    public Taller(int plazas) {
        if (plazas < 1) {
            throw new IllegalArgumentException("Plazas no válidas: " + plazas);
        }
        this.plazas = plazas;
    }

    public boolean inscribir(String persona) {
        boolean nueva = !inscritos.contains(persona) && !espera.contains(persona);
        boolean entra = nueva && libres() > 0;
        if (entra) {
            inscritos.add(persona);
        } else if (nueva) {
            espera.add(persona);
        }
        return entra;
    }

    public boolean anular(String persona) {
        boolean estabaInscrita = inscritos.remove(persona);
        if (estabaInscrita && !espera.isEmpty()) {
            inscritos.add(espera.remove(0));
        }
        return estabaInscrita || espera.remove(persona);
    }

    public int libres() {
        return plazas - inscritos.size();
    }

    public List<String> enEspera() {
        return new ArrayList<>(espera);
    }
}
