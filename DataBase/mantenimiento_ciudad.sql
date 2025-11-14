-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Servidor: 127.0.0.1
-- Tiempo de generación: 23-10-2025 a las 16:43:49
-- Versión del servidor: 10.4.32-MariaDB
-- Versión de PHP: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

-- Base de datos: `mantenimiento_ciudad`
--

-- --------------------------------------------------------

-- Estructura de tabla para la tabla `asignaciones`
CREATE TABLE `asignaciones` (
  `id_asignacion` int(11) NOT NULL AUTO_INCREMENT,
  `id_reporte` int(11) NOT NULL,
  `id_tecnico` int(11) NOT NULL,
  `estado_asignacion` enum('ASIGNADO','EN_ATENCION','COMPLETADO') NOT NULL DEFAULT 'ASIGNADO',
  `fecha_asignacion` datetime NOT NULL DEFAULT current_timestamp(),
  `fecha_fin` datetime DEFAULT NULL,
  `comentario` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id_asignacion`),
  KEY `fk_asig_rep_tec` (`id_reporte`, `id_tecnico`),
  CONSTRAINT `fk_asig_rep` FOREIGN KEY (`id_reporte`) REFERENCES `reportes` (`id_reporte`) ON DELETE CASCADE,
  CONSTRAINT `fk_asig_tec` FOREIGN KEY (`id_tecnico`) REFERENCES `usuarios` (`id_usuario`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Volcado de datos para la tabla `asignaciones`
INSERT INTO `asignaciones` (`id_asignacion`, `id_reporte`, `id_tecnico`, `estado_asignacion`, `fecha_asignacion`, `fecha_fin`, `comentario`) VALUES
(1, 1, 3, 'ASIGNADO', '2025-10-17 12:41:24', NULL, 'arregla');

-- --------------------------------------------------------

-- Estructura de tabla para la tabla `categorias`
CREATE TABLE `categorias` (
  `id_categoria` int(11) NOT NULL AUTO_INCREMENT,
  `nombre` varchar(80) NOT NULL,
  `descripcion` varchar(200) DEFAULT NULL,
  PRIMARY KEY (`id_categoria`),
  UNIQUE KEY `nombre` (`nombre`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Volcado de datos para la tabla `categorias`
INSERT INTO `categorias` (`id_categoria`, `nombre`, `descripcion`) VALUES
(1, 'Bache', 'Daño en pavimento'),
(2, 'Luminaria', 'Falla de iluminación'),
(3, 'Sanitario', 'Baños o plomería'),
(4, 'Mobiliario', 'Bancas, mesas, etc.');

-- --------------------------------------------------------

-- Estructura de tabla para la tabla `evidencias`
CREATE TABLE `evidencias` (
  `id_evidencia` int(11) NOT NULL AUTO_INCREMENT,
  `id_reporte` int(11) NOT NULL,
  `url_archivo` varchar(500) NOT NULL,
  `descripcion` varchar(255) DEFAULT NULL,
  `fecha_carga` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id_evidencia`),
  CONSTRAINT `fk_evi_rep` FOREIGN KEY (`id_reporte`) REFERENCES `reportes` (`id_reporte`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

-- Estructura de tabla para la tabla `historial_estados`
CREATE TABLE `historial_estados` (
  `id_historial` int(11) NOT NULL AUTO_INCREMENT,
  `id_reporte` int(11) NOT NULL,
  `estado` enum('ABIERTO','EN_PROGRESO','RESUELTO','CERRADO','RECHAZADO') NOT NULL,
  `fecha_evento` datetime NOT NULL DEFAULT current_timestamp(),
  `comentario` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id_historial`),
  KEY `fk_hist_rep_estado` (`id_reporte`, `estado`),
  CONSTRAINT `fk_hist_rep` FOREIGN KEY (`id_reporte`) REFERENCES `reportes` (`id_reporte`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Volcado de datos para la tabla `historial_estados`
INSERT INTO `historial_estados` (`id_historial`, `id_reporte`, `estado`, `fecha_evento`, `comentario`) VALUES
(1, 1, 'ABIERTO', '2025-10-17 12:40:58', 'Reporte creado'),
(2, 1, 'EN_PROGRESO', '2025-10-17 12:41:24', 'Asignado a técnico');

-- --------------------------------------------------------

-- Estructura de tabla para la tabla `prioridades`
CREATE TABLE `prioridades` (
  `id_prioridad` int(11) NOT NULL AUTO_INCREMENT,
  `nombre` varchar(40) NOT NULL,
  `sla_horas` int(11) NOT NULL,
  PRIMARY KEY (`id_prioridad`),
  UNIQUE KEY `nombre` (`nombre`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Volcado de datos para la tabla `prioridades`
INSERT INTO `prioridades` (`id_prioridad`, `nombre`, `sla_horas`) VALUES
(1, 'Baja', 120),
(2, 'Media', 72),
(3, 'Alta', 48),
(4, 'Crítica', 24);

-- --------------------------------------------------------

-- Estructura de tabla para la tabla `reportes`
CREATE TABLE `reportes` (
  `id_reporte` int(11) NOT NULL AUTO_INCREMENT,
  `id_reporta` int(11) NOT NULL,
  `id_categoria` int(11) NOT NULL,
  `id_prioridad` int(11) NOT NULL,
  `titulo` varchar(140) NOT NULL,
  `descripcion` text NOT NULL,
  `direccion` varchar(180) DEFAULT NULL,
  `lat` decimal(9,6) DEFAULT NULL,
  `lon` decimal(9,6) DEFAULT NULL,
  `estado` enum('ABIERTO','EN_PROGRESO','RESUELTO','CERRADO','RECHAZADO') NOT NULL DEFAULT 'ABIERTO',
  `fecha_creacion` datetime NOT NULL DEFAULT current_timestamp(),
  `fecha_cierre` datetime DEFAULT NULL,
  `calificacion` tinyint(4) DEFAULT NULL,
  `motivo_rechazo` varchar(200) DEFAULT NULL,
  PRIMARY KEY (`id_reporte`),
  KEY `fk_rep_user` (`id_reporta`),
  KEY `idx_rep_estado` (`estado`),
  KEY `idx_rep_cat` (`id_categoria`),
  KEY `idx_rep_pri` (`id_prioridad`),
  KEY `idx_rep_geo` (`lat`,`lon`),
  CONSTRAINT `fk_rep_cat` FOREIGN KEY (`id_categoria`) REFERENCES `categorias` (`id_categoria`),
  CONSTRAINT `fk_rep_pri` FOREIGN KEY (`id_prioridad`) REFERENCES `prioridades` (`id_prioridad`),
  CONSTRAINT `fk_rep_user` FOREIGN KEY (`id_reporta`) REFERENCES `usuarios` (`id_usuario`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Volcado de datos para la tabla `reportes`
INSERT INTO `reportes` (`id_reporte`, `id_reporta`, `id_categoria`, `id_prioridad`, `titulo`, `descripcion`, `direccion`, `lat`, `lon`, `estado`, `fecha_creacion`, `fecha_cierre`, `calificacion`, `motivo_rechazo`) VALUES
(1, 1, 1, 3, 'Bache', 'Bache grande', '', NULL, NULL, 'EN_PROGRESO', '2025-10-17 12:40:58', NULL, NULL, NULL);

-- --------------------------------------------------------

-- Estructura de tabla para la tabla `usuarios`
CREATE TABLE `usuarios` (
  `id_usuario` int(11) NOT NULL AUTO_INCREMENT,
  `nombre` varchar(120) NOT NULL,
  `email` varchar(120) NOT NULL,
  `telefono` varchar(15) DEFAULT NULL,
  `rol` enum('CIUDADANO','TECNICO','SUPERVISOR') NOT NULL,
  `activo` tinyint(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (`id_usuario`),
  UNIQUE KEY `email` (`email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Volcado de datos para la tabla `usuarios`
INSERT INTO `usuarios` (`id_usuario`, `nombre`, `email`, `telefono`, `rol`,
