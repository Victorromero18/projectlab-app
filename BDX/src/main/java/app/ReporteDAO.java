package app;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class ReporteDAO {

    public int crearReporte(int idReporta, int idCategoria, int idPrioridad,
                            String titulo, String descripcion,
                            String direccion, Double lat, Double lon) throws SQLException {

        String sql = "INSERT INTO reportes(id_reporta,id_categoria,id_prioridad,titulo,descripcion,direccion,lat,lon) VALUES(?,?,?,?,?,?,?,?)";
        String hist = "INSERT INTO historial_estados(id_reporte, estado, comentario) VALUES(?, 'ABIERTO', 'Reporte creado')";

        try (Connection c = DB.get()) {

            c.setAutoCommit(false);
            int nuevoId;

            // Crear reporte
            try (PreparedStatement ps = c.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {

                ps.setInt(1, idReporta);
                ps.setInt(2, idCategoria);
                ps.setInt(3, idPrioridad);
                ps.setString(4, titulo);
                ps.setString(5, descripcion);
                ps.setString(6, direccion);

                if (lat == null)
                    ps.setNull(7, Types.DECIMAL);
                else
                    ps.setBigDecimal(7, java.math.BigDecimal.valueOf(lat));

                if (lon == null)
                    ps.setNull(8, Types.DECIMAL);
                else
                    ps.setBigDecimal(8, java.math.BigDecimal.valueOf(lon));

                ps.executeUpdate();

                try (ResultSet keys = ps.getGeneratedKeys()) {
                    if (!keys.next()) throw new SQLException("No se generó ID del reporte");
                    nuevoId = keys.getInt(1);
                }
            }

            // Insertar historial
            try (PreparedStatement p2 = c.prepareStatement(hist)) {
                p2.setInt(1, nuevoId);
                p2.executeUpdate();
            }

            c.commit();
            return nuevoId;
        }
    }

    public void cambiarEstado(int idReporte, String nuevoEstado, String comentario) throws SQLException {
        String upd = "UPDATE reportes SET estado=? WHERE id_reporte=?";
        String hist = "INSERT INTO historial_estados(id_reporte, estado, comentario) VALUES(?,?,?)";

        try (Connection c = DB.get()) {

            c.setAutoCommit(false);

            // Update estado
            try (PreparedStatement p1 = c.prepareStatement(upd)) {
                p1.setString(1, nuevoEstado);
                p1.setInt(2, idReporte);
                p1.executeUpdate();
            }

            // Insertar historial
            try (PreparedStatement p2 = c.prepareStatement(hist)) {
                p2.setInt(1, idReporte);
                p2.setString(2, nuevoEstado);
                p2.setString(3, comentario);
                p2.executeUpdate();
            }

            c.commit();
        }
    }

    public void cerrarReporte(int idReporte, Integer calificacion, String comentarioCierre) throws SQLException {

        String sel = "SELECT estado FROM reportes WHERE id_reporte=?";
        String upd = "UPDATE reportes SET estado='CERRADO', fecha_cierre=NOW(), calificacion=? WHERE id_reporte=?";
        String hist = "INSERT INTO historial_estados(id_reporte, estado, comentario) VALUES(?, 'CERRADO', ?)";

        try (Connection c = DB.get()) {

            c.setAutoCommit(false);

            // Validar estado actual
            try (PreparedStatement s = c.prepareStatement(sel)) {
                s.setInt(1, idReporte);
                try (ResultSet rs = s.executeQuery()) {

                    if (!rs.next())
                        throw new SQLException("Reporte no existe");

                    String estado = rs.getString(1);

                    if (!"RESUELTO".equals(estado))
                        throw new SQLException("Solo se puede cerrar un reporte RESUELTO");
                }
            }

            // Actualizar reporte
            try (PreparedStatement u = c.prepareStatement(upd)) {
                if (calificacion == null)
                    u.setNull(1, Types.TINYINT);
                else
                    u.setInt(1, calificacion);

                u.setInt(2, idReporte);
                u.executeUpdate();
            }

            // Registrar historial
            try (PreparedStatement h = c.prepareStatement(hist)) {
                h.setInt(1, idReporte);
                h.setString(2, comentarioCierre);
                h.executeUpdate();
            }

            c.commit();
        }
    }

    public List<String> vistaSLA() throws SQLException {

        String q = "SELECT id_reporte, titulo, prioridad, sla_horas, horas_transcurridas, cumple_sla FROM v_reporte_sla ORDER BY id_reporte DESC";
        List<String> out = new ArrayList<>();

        try (Connection c = DB.get();
             PreparedStatement ps = c.prepareStatement(q);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                out.add(String.format(
                        "#%d %s | %s SLA=%dh trans=%dh cumple=%s",
                        rs.getInt("id_reporte"),
                        rs.getString("titulo"),
                        rs.getString("prioridad"),
                        rs.getInt("sla_horas"),
                        rs.getInt("horas_transcurridas"),
                        rs.getBoolean("cumple_sla")
                ));
            }
        }

        return out;
    }
}
