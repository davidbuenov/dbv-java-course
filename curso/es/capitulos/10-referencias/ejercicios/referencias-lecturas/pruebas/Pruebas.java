public class Pruebas {
    public static void main(String[] args) {
        int[] datos = {70, 82, 75};
        Registro registro = new Registro(datos);
        Comprobar.igual("la máxima", 82, registro.maxima());
        datos[0] = 999;
        Comprobar.igual("tras cambiar el array de fuera", 82, registro.maxima());
        registro.getLecturas()[1] = 500;
        Comprobar.igual("tras cambiar el que devuelve", 82, registro.maxima());
        Comprobar.igual("los datos siguen igual", new int[] {70, 82, 75}, registro.getLecturas());
    }
}
