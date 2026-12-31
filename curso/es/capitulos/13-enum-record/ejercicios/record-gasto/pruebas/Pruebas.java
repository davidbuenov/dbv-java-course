public class Pruebas {
    public static void main(String[] args) {
        Viaje v = new Viaje();
        Comprobar.cierto("sin gastos no hay mayor", v.mayor() == null);
        Comprobar.igual("sin gastos suma", 0, v.total(Categoria.COMIDA));
        v.anotar(new Gasto("tren", Categoria.TRANSPORTE, 6200));
        v.anotar(new Gasto("bocadillo", Categoria.COMIDA, 450));
        v.anotar(new Gasto("cena", Categoria.COMIDA, 1800));
        Comprobar.igual("comida", 2250, v.total(Categoria.COMIDA));
        Comprobar.igual("transporte", 6200, v.total(Categoria.TRANSPORTE));
        Comprobar.igual("otros", 0, v.total(Categoria.OTROS));
        Comprobar.igual("el mayor", new Gasto("tren", Categoria.TRANSPORTE, 6200), v.mayor());
        Comprobar.igual("5000 no es caro", false, new Gasto("x", Categoria.OTROS, 5000).esCaro());
        Comprobar.igual("5001 sí", true, new Gasto("x", Categoria.OTROS, 5001).esCaro());
    }
}
