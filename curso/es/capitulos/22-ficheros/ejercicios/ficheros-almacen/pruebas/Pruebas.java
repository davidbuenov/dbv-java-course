import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.List;

public class Pruebas {
    public static void main(String[] args) throws IOException {
        Path ruta = Path.of("prueba.txt");
        FicheroMateriales f = new FicheroMateriales(ruta);
        List<Material> lista = List.of(new Material("S-07", "silla", 14.5), new Material("M-02", "muleta", 0.8));
        Comprobar.igual("la primera vez, vacía", List.of(), f.cargar());
        f.guardar(lista);
        Comprobar.igual("el formato", "S-07;silla;14.5", Files.readAllLines(ruta).get(0));
        Comprobar.igual("vuelve lo mismo", lista, f.cargar());
        f.guardar(lista);
        Comprobar.igual("guardar dos veces no duplica", 2, f.cargar().size());
        Files.writeString(ruta, "S-07;silla;14.5\n\n   \nM-02;muleta;0.8\n");
        Comprobar.igual("salta las líneas en blanco", lista, f.cargar());
    }
}
