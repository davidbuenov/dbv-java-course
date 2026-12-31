public class Pruebas {
    public static void main(String[] args) {
        Comprobar.igual("publicación", "Atlas (1990)", new Publicacion("Atlas", 1990).toString());
        Comprobar.igual("revista", "Tuercas (2024), n.º 7", new Revista("Tuercas", 2024, 7).toString());
        Comic c = new Comic("Chispa", 2000, "Eva");
        Comprobar.igual("cómic", "Chispa (2000), dibujos de Eva", c.toString());
        Comprobar.igual("a los 25 no", false, c.esAntiguo(2025));
        Comprobar.igual("a los 26 sí", true, c.esAntiguo(2026));
        Comprobar.cierto("una revista es una publicación", new Revista("T", 2024, 1) instanceof Publicacion);
    }
}
