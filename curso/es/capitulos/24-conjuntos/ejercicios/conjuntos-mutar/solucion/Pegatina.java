public class Pegatina {
    private final String color;

    public Pegatina(String color) {
        this.color = color;
    }

    public Pegatina pintar(String nuevo) {
        return new Pegatina(nuevo);
    }

    @Override
    public boolean equals(Object o) {
        return o instanceof Pegatina p && color.equals(p.color);
    }

    @Override
    public int hashCode() {
        return color.hashCode();
    }
}
