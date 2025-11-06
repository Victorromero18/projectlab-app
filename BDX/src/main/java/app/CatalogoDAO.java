package app;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class CatalogoDAO {

    // Clase interna para representar una opción (ID + texto)
    public static class Opcion {
        public final int id;
        public final String etiqueta;

        public Opcion(int id, String etiqueta) {
            this.id = id;
            this.etiqueta = etiqueta;
        }

        @Override
        public String toString() {
            return id + " - " + etiqueta;
        }
    }

    // 🔹 Lista las categorías
    public List<Opcion> categorias() throws SQLException {
        String q = "SELECT id_categoria, CONCAT(nombre,' (',IFNULL(descripcion,''),')') FROM categorias ORDER BY id_categoria";
        try (Connection c = DB.get();
             PreparedStatement ps = c.prepareStatement(q);
             ResultSet rs = ps.executeQuery()) {
            List<Opcion> out = new ArrayList<>();
            while (rs.next()) out.add(new Opcion(rs.getInt(1), rs.getString(2)));
            return out;
        }
    }

    // 🔹 Lista las prioridades con su SLA
    public List<Opcion> prioridades() throws SQLException {
        String q = "SELECT id_prioridad, CONCAT(nombre,' | SLA=',sla_horas,'h') FROM prioridades ORDER BY id_prioridad";
        try (Connection c = DB.get();
             PreparedStatement ps = c.prepareStatement(q);
             ResultSet rs = ps.executeQuery()) {
            List<Opcion> out = new ArrayList<>();
            while (rs.next()) out.add(new Opcion(rs.getInt(1), rs.getString(2)));
            return out;
        }
    }

    // 🔹 Lista los usuarios por rol (CIUDADANO, TECNICO, SUPERVISOR)
    public List<Opcion> usuariosPorRol(String rol) throws SQLException {
        String q = "SELECT id_usuario, CONCAT(nombre,' <',email,'>') FROM usuarios WHERE rol=? AND activo=TRUE ORDER BY id_usuario";
        try (Connection c = DB.get();
             PreparedStatement ps = c.prepareStatement(q)) {
            ps.setString(1, rol);
            try (ResultSet rs = ps.executeQuery()) {
                List<Opcion> out = new ArrayList<>();
                while (rs.next()) out.add(new Opcion(rs.getInt(1), rs.getString(2)));
                return out;
            }
        }
    }

    // 🔹 Lista reportes por estado (ABIERTO, EN_PROGRESO, RESUELTO, etc.)
    public List<Opcion> reportesPorEstado(String estado) throws SQLException {
        String q = "SELECT id_reporte, CONCAT('#',id_reporte,' [',estado,'] ',titulo) FROM reportes WHERE estado=? ORDER BY id_reporte DESC";
        try (Connection c = DB.get();
             PreparedStatement ps = c.prepareStatement(q)) {
            ps.setString(1, estado);
            try (ResultSet rs = ps.executeQuery()) {
                List<Opcion> out = new ArrayList<>();
                while (rs.next()) out.add(new Opcion(rs.getInt(1), rs.getString(2)));
                return out;
            }
        }
    }

    // 🔹 Lista las asignaciones abiertas (ASIGNADO, EN_ATENCION)
    public List<Opcion> asignacionesAbiertas() throws SQLException {
        String q = """
            SELECT a.id_asignacion,
                   CONCAT('[',a.estado_asignacion,'] Asig#',a.id_asignacion,' -> Rep#',a.id_reporte)
            FROM asignaciones a
            WHERE a.estado_asignacion IN ('ASIGNADO','EN_ATENCION')
            ORDER BY a.id_asignacion DESC
        """;
        try (Connection c = DB.get();
             PreparedStatement ps = c.prepareStatement(q);
             ResultSet rs = ps.executeQuery()) {
            List<Opcion> out = new ArrayList<>();
            while (rs.next()) out.add(new Opcion(rs.getInt(1), rs.getString(2)));
            return out;
        }
    }

    // 🔹 Imprime listas de opciones
    public static void imprimirOpciones(String titulo, List<Opcion> ops) {
        System.out.println("\n== " + titulo + " ==");
        if (ops.isEmpty()) {
            System.out.println("(no hay opciones disponibles)");
            return;
        }
        for (Opcion o : ops) System.out.println(o);
        System.out.println("(Elige el ID de la lista anterior)");
    }
}
