package app;

import java.util.List;
import java.util.Scanner;

public class Main {
    private static final Scanner sc = new Scanner(System.in);

    public static void main(String[] args) {
        ReporteDAO reporteDAO = new ReporteDAO();
        AsignacionDAO asignacionDAO = new AsignacionDAO();
        CatalogoDAO catalogoDAO = new CatalogoDAO();

        System.out.println("=== Mantenimiento Ciudad (Demo CLI) ===");
        while (true) {
            System.out.println("\n1) Crear reporte");
            System.out.println("2) Asignar técnico a reporte");
            System.out.println("3) Completar atención (marca reporte RESUELTO)");
            System.out.println("4) Cerrar reporte (y calificar)");
            System.out.println("5) Ver vista SLA");
            System.out.println("0) Salir");
            System.out.print("> ");
            String op = sc.nextLine().trim();
            try {
                switch (op) {
                    case "1" -> crearReporte(reporteDAO, catalogoDAO);
                    case "2" -> asignarTecnico(asignacionDAO, catalogoDAO);
                    case "3" -> completarAtencion(asignacionDAO, catalogoDAO);
                    case "4" -> cerrarReporte(reporteDAO, catalogoDAO);
                    case "5" -> verSLA(reporteDAO);
                    case "0" -> { System.out.println("Bye!"); sc.close(); return; }
                    default -> System.out.println("Opción inválida");
                }
            } catch (Exception e) {
                System.out.println("ERROR: " + e.getMessage());
            }
        }
    }

    // =======================================================
    // CREAR REPORTE
    // =======================================================
    private static void crearReporte(ReporteDAO dao, CatalogoDAO cat) throws Exception {
        List<CatalogoDAO.Opcion> ciudadanos = cat.usuariosPorRol("CIUDADANO");
        CatalogoDAO.imprimirOpciones("Usuarios (CIUDADANO)", ciudadanos);
        if (ciudadanos.isEmpty()) {
            System.out.println("No hay usuarios ciudadanos registrados.");
            return;
        }
        int idReporta = leerIdValido(ciudadanos, "id_reporta");

        List<CatalogoDAO.Opcion> cats = cat.categorias();
        CatalogoDAO.imprimirOpciones("Categorías", cats);
        if (cats.isEmpty()) {
            System.out.println("No hay categorías en la BD.");
            return;
        }
        int idCat = leerIdValido(cats, "id_categoria");

        List<CatalogoDAO.Opcion> pris = cat.prioridades();
        CatalogoDAO.imprimirOpciones("Prioridades", pris);
        if (pris.isEmpty()) {
            System.out.println("No hay prioridades cargadas.");
            return;
        }
        int idPri = leerIdValido(pris, "id_prioridad");

        System.out.print("Título: ");
        String titulo = sc.nextLine();
        System.out.print("Descripción: ");
        String desc = sc.nextLine();
        System.out.print("Dirección (opcional): ");
        String dir = sc.nextLine();

        System.out.print("Lat (ENTER si nulo): ");
        String sLat = sc.nextLine().trim();
        System.out.print("Lon (ENTER si nulo): ");
        String sLon = sc.nextLine().trim();
        Double lat = sLat.isEmpty() ? null : Double.valueOf(sLat);
        Double lon = sLon.isEmpty() ? null : Double.valueOf(sLon);

        int id = dao.crearReporte(idReporta, idCat, idPri, titulo, desc, dir, lat, lon);
        System.out.println("✅ Reporte creado con id=" + id + " (estado ABIERTO)");
    }

    // =======================================================
    // ASIGNAR TÉCNICO
    // =======================================================
    private static void asignarTecnico(AsignacionDAO dao, CatalogoDAO cat) throws Exception {
        List<CatalogoDAO.Opcion> abiertos = cat.reportesPorEstado("ABIERTO");
        CatalogoDAO.imprimirOpciones("Reportes ABIERTO", abiertos);
        if (abiertos.isEmpty()) {
            System.out.println("No hay reportes ABIERTO disponibles.");
            return;
        }
        int idRep = leerIdValido(abiertos, "id_reporte");

        List<CatalogoDAO.Opcion> tecnicos = cat.usuariosPorRol("TECNICO");
        CatalogoDAO.imprimirOpciones("Técnicos disponibles", tecnicos);
        if (tecnicos.isEmpty()) {
            System.out.println("No hay técnicos activos.");
            return;
        }
        int idTec = leerIdValido(tecnicos, "id_tecnico");

        System.out.print("Comentario: ");
        String com = sc.nextLine();

        int idAsig = dao.asignarTecnico(idRep, idTec, com);
        System.out.println("✅ Asignación creada id=" + idAsig + ". (Reporte pasa a EN_PROGRESO)");
    }

    // =======================================================
    // COMPLETAR ATENCIÓN
    // =======================================================
    private static void completarAtencion(AsignacionDAO dao, CatalogoDAO cat) throws Exception {
        List<CatalogoDAO.Opcion> asigns = cat.asignacionesAbiertas();
        CatalogoDAO.imprimirOpciones("Asignaciones abiertas", asigns);
        if (asigns.isEmpty()) {
            System.out.println("No hay asignaciones abiertas.");
            return;
        }
        int idAsig = leerIdValido(asigns, "id_asignacion");

        System.out.print("Comentario final: ");
        String com = sc.nextLine();
        dao.completarAtencion(idAsig, com);
        System.out.println("✅ Atención completada. Reporte marcado como RESUELTO.");
    }

    // =======================================================
    // CERRAR REPORTE
    // =======================================================
    private static void cerrarReporte(ReporteDAO dao, CatalogoDAO cat) throws Exception {
        List<CatalogoDAO.Opcion> resueltos = cat.reportesPorEstado("RESUELTO");
        CatalogoDAO.imprimirOpciones("Reportes RESUELTO", resueltos);
        if (resueltos.isEmpty()) {
            System.out.println("No hay reportes RESUELTO para cerrar.");
            return;
        }
        int idRep = leerIdValido(resueltos, "id_reporte");

        Integer calif = null;
        while (true) {
            System.out.print("Calificación (1..5 o ENTER): ");
            String cal = sc.nextLine().trim();
            if (cal.isEmpty()) break;
            try {
                int n = Integer.parseInt(cal);
                if (n < 1 || n > 5) {
                    System.out.println("Calificación inválida (1 a 5).");
                    continue;
                }
                calif = n;
                break;
            } catch (Exception e) {
                System.out.println("Valor inválido.");
            }
        }

        System.out.print("Comentario de cierre: ");
        String com = sc.nextLine();

        dao.cerrarReporte(idRep, calif, com);
        System.out.println("✅ Reporte CERRADO.");
    }

    // =======================================================
    // VISTA SLA
    // =======================================================
    private static void verSLA(ReporteDAO dao) throws Exception {
        var rows = dao.vistaSLA();
        if (rows.isEmpty()) {
            System.out.println("(sin datos)");
            return;
        }
        rows.forEach(System.out::println);
    }

    // =======================================================
    // VALIDACIÓN DE IDs
    // =======================================================
    private static int leerIdValido(List<CatalogoDAO.Opcion> ops, String label) {
        while (true) {
            int id = leerEntero(label);
            boolean ok = ops.stream().anyMatch(o -> o.id == id);
            if (ok) return id;
            System.out.println("ID no válido, selecciona uno de la lista.");
        }
    }

    // =======================================================
    // LEER ENTERO SEGURO
    // =======================================================
    private static int leerEntero(String label) {
        while (true) {
            try {
                System.out.print(label + ": ");
                return Integer.parseInt(sc.nextLine().trim());
            } catch (NumberFormatException e) {
                System.out.println("Valor inválido, intenta de nuevo.");
            }
        }
    }
}
