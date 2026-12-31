public enum Jugada {
    PIEDRA, PAPEL, TIJERA;

    public boolean ganaA(Jugada otra) {
        Jugada vencida = switch (this) {
            case PIEDRA -> TIJERA;
            case PAPEL -> PIEDRA;
            case TIJERA -> PAPEL;
        };
        return otra == vencida;
    }

    public String contra(Jugada otra) {
        String resultado = "pierde";
        if (this == otra) {
            resultado = "empate";
        } else if (ganaA(otra)) {
            resultado = "gana";
        }
        return resultado;
    }
}
