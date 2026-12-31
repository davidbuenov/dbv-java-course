public class Botella {
    // Cuántos vasos enteros hacen falta para llenar la botella
    static int vasos(int capacidad, int vaso) {
        int litros = 0;
        int cuenta = 0;
        while (litros <= capacidad) {
            litros += vaso;
            cuenta++;
        }
        return cuenta;
    }
}
