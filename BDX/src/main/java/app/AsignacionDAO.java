package app;

import java.sql.*;

public class AsignacionDAO {

    public int asignarTecnico(int idReporte, int idTecnico, String comentario) throws SQLException {
        String ins = "INSERT INTO asignaciones(id_reporte, id_tecnico, comentario) VALUES(?,?,?)";
        String selEstado = "SELECT estado FROM reportes WHERE id_reporte=?";
        String updRep = "UPDATE reportes SET estado='EN_PROGRESO' WHERE id_reporte=? AND estado='ABIERTO'";
        String hist = "INSERT INTO historial_estados(id_reporte, estado, comentario) VALUES(?, 'EN_PROGRESO', 'Asignado a técnico')";
        try (Connection c = DB.get()) {
            c.setAutoCommit(false);
            int newId;
            try (PreparedStatement p = c.prepareStatement(ins, Statement.RETURN_GENERATED_KEYS)) {
                p.setInt(1, idReporte);
                p.setInt(2, idTecnico);
                p.setString(3, comentario);
                p.executeUpdate();
                ResultSet keys = p.getGeneratedKeys();
                keys.next();
                newId = keys.getInt(1);
            }
            try (PreparedStatement s = c.prepareStatement(selEstado)) {
                s.setInt(1, idReporte);
                ResultSet rs = s.executeQuery();
                if (rs.next() && "ABIERTO".equals(rs.getString(1))) {
                    try (PreparedStatement u = c.prepareStatement(updRep)) {
                        u.setInt(1, idReporte);
                        u.executeUpdate();
                    }
                    try (PreparedStatement h = c.prepareStatement(hist)) {
                        h.setInt(1, idReporte);
                        h.executeUpdate();
                    }
                }
            }
            c.commit();
            return newId;
        }
    }

    public void completarAtencion(int idAsignacion, String comentarioFin) throws SQLException {
        String sel = "SELECT id_reporte FROM asignaciones WHERE id_asignacion=?";
        String updAsig = "UPDATE asignaciones SET estado_asignacion='COMPLETADO', fecha_fin=NOW(), comentario=? WHERE id_asignacion=?";
        String hist = "INSERT INTO historial_estados(id_reporte, estado, comentario) VALUES(?, 'RESUELTO', ?)";
        String updRep = "UPDATE reportes SET estado='RESUELTO' WHERE id_reporte=?";
        try (Connection c = DB.get()) {
            c.setAutoCommit(false);
            int idReporte;
            try (PreparedStatement s = c.prepareStatement(sel)) {
                s.setInt(1, idAsignacion);
                ResultSet rs = s.executeQuery();
                if (!rs.next()) throw new SQLException("Asignación no existe");
                idReporte = rs.getInt(1);
            }
            try (PreparedStatement u = c.prepareStatement(updAsig)) {
                u.setString(1, comentarioFin);
                u.setInt(2, idAsignacion);
                u.executeUpdate();
            }
            try (PreparedStatement h = c.prepareStatement(hist)) {
                h.setInt(1, idReporte);
                h.setString(2, "Trabajo completado por técnico");
                h.executeUpdate();
            }
            try (PreparedStatement ur = c.prepareStatement(updRep)) {
                ur.setInt(1, idReporte);
                ur.executeUpdate();
            }
            c.commit();
        }
    }
}
