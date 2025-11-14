package app;

import java.time.LocalDateTime;

public class Reporte {
    public int idReporte;
    public int idReporta;
    public int idCategoria;
    public int idPrioridad;
    public String titulo;
    public String descripcion;
    public String direccion;
    public Double lat;
    public Double lon;
    public String estado;
    public LocalDateTime fechaCreacion;
    public LocalDateTime fechaCierre;

    // Constructor opcional (no rompe nada)
    public Reporte() {}

    @Override
    public String toString() {
        return String.format("#%d [%s] %s (cat=%d pri=%d) por usr=%d",
                idReporte, estado, titulo, idCategoria, idPrioridad, idReporta);
    }
}
