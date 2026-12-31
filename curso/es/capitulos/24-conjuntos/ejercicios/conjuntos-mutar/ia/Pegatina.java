public class Pegatina {
    private String color;

    public Pegatina(String color) {
        this.color = color;
    }

    public Pegatina pintar(String nuevo) {
        color = nuevo;
        return this;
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
