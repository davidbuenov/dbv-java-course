import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.List;

public class FicheroPrestamos {
    private static final int CAMPOS = 3;

    private final Path ruta;

    public FicheroPrestamos(Path ruta) {
        this.ruta = ruta;
    }

    public void guardar(List<Prestamo> prestamos) throws IOException {
        StringBuilder sb = new StringBuilder();
        for (Prestamo p : prestamos) {
            sb.append(p.codigo() + ";" + p.persona() + ";" + p.dia() + "\n");
        }
        Files.writeString(ruta, sb.toString());
    }

    public List<Prestamo> cargar() throws IOException {
        List<Prestamo> prestamos = new ArrayList<>();
        if (Files.exists(ruta)) {
            int numero = 0;
            for (String linea : Files.readAllLines(ruta)) {
                numero++;
                if (!linea.isBlank()) {
                    prestamos.add(leerLinea(linea, numero));
                }
            }
        }
        return prestamos;
    }

    private static Prestamo leerLinea(String linea, int numero) {
        String aviso = "Línea " + numero + ": " + linea;
        String[] campos = linea.split(";", -1);
        if (campos.length != CAMPOS) {
            throw new IllegalArgumentException(aviso);
        }
        try {
            return new Prestamo(campos[0], campos[1], Integer.parseInt(campos[2].strip()));
        } catch (NumberFormatException e) {
            throw new IllegalArgumentException(aviso);
        }
    }
}
