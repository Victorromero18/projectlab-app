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

--
-- Base de datos: `mantenimiento_ciudad`
--

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `asignaciones`
--

CREATE TABLE `asignaciones` (
  `id_asignacion` int(11) NOT NULL,
  `id_reporte` int(11) NOT NULL,
  `id_tecnico` int(11) NOT NULL,
  `estado_asignacion` enum('ASIGNADO','EN_ATENCION','COMPLETADO') NOT NULL DEFAULT 'ASIGNADO',
  `fecha_asignacion` datetime NOT NULL DEFAULT current_timestamp(),
  `fecha_fin` datetime DEFAULT NULL,
  `comentario` varchar(200) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `asignaciones`
--

INSERT INTO `asignaciones` (`id_asignacion`, `id_reporte`, `id_tecnico`, `estado_asignacion`, `fecha_asignacion`, `fecha_fin`, `comentario`) VALUES
(1, 1, 3, 'ASIGNADO', '2025-10-17 12:41:24', NULL, 'arregla');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `categorias`
--

CREATE TABLE `categorias` (
  `id_categoria` int(11) NOT NULL,
  `nombre` varchar(80) NOT NULL,
  `descripcion` varchar(200) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `categorias`
--

INSERT INTO `categorias` (`id_categoria`, `nombre`, `descripcion`) VALUES
(1, 'Bache', 'Da?o en pavimento'),
(2, 'Luminaria', 'Falla de iluminaci?n'),
(3, 'Sanitario', 'Ba?os o plomer?a'),
(4, 'Mobiliario', 'Bancas, mesas, etc.');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `evidencias`
--

CREATE TABLE `evidencias` (
  `id_evidencia` int(11) NOT NULL,
  `id_reporte` int(11) NOT NULL,
  `url_archivo` varchar(255) NOT NULL,
  `descripcion` varchar(200) DEFAULT NULL,
  `fecha_carga` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `historial_estados`
--

CREATE TABLE `historial_estados` (
  `id_historial` int(11) NOT NULL,
  `id_reporte` int(11) NOT NULL,
  `estado` enum('ABIERTO','EN_PROGRESO','RESUELTO','CERRADO','RECHAZADO') NOT NULL,
  `fecha_evento` datetime NOT NULL DEFAULT current_timestamp(),
  `comentario` varchar(200) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `historial_estados`
--

INSERT INTO `historial_estados` (`id_historial`, `id_reporte`, `estado`, `fecha_evento`, `comentario`) VALUES
(1, 1, 'ABIERTO', '2025-10-17 12:40:58', 'Reporte creado'),
(2, 1, 'EN_PROGRESO', '2025-10-17 12:41:24', 'Asignado a técnico');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `prioridades`
--

CREATE TABLE `prioridades` (
  `id_prioridad` int(11) NOT NULL,
  `nombre` varchar(40) NOT NULL,
  `sla_horas` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `prioridades`
--

INSERT INTO `prioridades` (`id_prioridad`, `nombre`, `sla_horas`) VALUES
(1, 'Baja', 120),
(2, 'Media', 72),
(3, 'Alta', 48),
(4, 'Cr?tica', 24);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `reportes`
--

CREATE TABLE `reportes` (
  `id_reporte` int(11) NOT NULL,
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
  `motivo_rechazo` varchar(200) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `reportes`
--

INSERT INTO `reportes` (`id_reporte`, `id_reporta`, `id_categoria`, `id_prioridad`, `titulo`, `descripcion`, `direccion`, `lat`, `lon`, `estado`, `fecha_creacion`, `fecha_cierre`, `calificacion`, `motivo_rechazo`) VALUES
(1, 1, 1, 3, 'Bache', 'Bache grande', '', NULL, NULL, 'EN_PROGRESO', '2025-10-17 12:40:58', NULL, NULL, NULL);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `usuarios`
--

CREATE TABLE `usuarios` (
  `id_usuario` int(11) NOT NULL,
  `nombre` varchar(120) NOT NULL,
  `email` varchar(120) NOT NULL,
  `telefono` varchar(20) DEFAULT NULL,
  `rol` enum('CIUDADANO','TECNICO','SUPERVISOR') NOT NULL,
  `activo` tinyint(1) NOT NULL DEFAULT 1
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `usuarios`
--

INSERT INTO `usuarios` (`id_usuario`, `nombre`, `email`, `telefono`, `rol`, `activo`) VALUES
(1, 'Mar?a L?pez', 'maria@uni.mx', '555-111-2222', 'CIUDADANO', 1),
(2, 'Juan P?rez', 'juan@uni.mx', '555-333-4444', 'CIUDADANO', 1),
(3, 'T?c. Ana Ruiz', 'ana.ruiz@uni.mx', '555-888-0000', 'TECNICO', 1),
(4, 'T?c. Luis Mora', 'luis@uni.mx', '555-777-0000', 'TECNICO', 1),
(5, 'Supervisor', 'sup@uni.mx', '555-999-0000', 'SUPERVISOR', 1);

-- --------------------------------------------------------

--
-- Estructura Stand-in para la vista `v_reporte_sla`
-- (Véase abajo para la vista actual)
--
CREATE TABLE `v_reporte_sla` (
`id_reporte` int(11)
,`titulo` varchar(140)
,`prioridad` varchar(40)
,`sla_horas` int(11)
,`horas_transcurridas` bigint(21)
,`cumple_sla` int(1)
);

-- --------------------------------------------------------

--
-- Estructura para la vista `v_reporte_sla`
--
DROP TABLE IF EXISTS `v_reporte_sla`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `v_reporte_sla`  AS SELECT `r`.`id_reporte` AS `id_reporte`, `r`.`titulo` AS `titulo`, `p`.`nombre` AS `prioridad`, `p`.`sla_horas` AS `sla_horas`, timestampdiff(HOUR,`r`.`fecha_creacion`,coalesce(`r`.`fecha_cierre`,current_timestamp())) AS `horas_transcurridas`, timestampdiff(HOUR,`r`.`fecha_creacion`,coalesce(`r`.`fecha_cierre`,current_timestamp())) <= `p`.`sla_horas` AS `cumple_sla` FROM (`reportes` `r` join `prioridades` `p` on(`p`.`id_prioridad` = `r`.`id_prioridad`)) ;

--
-- Índices para tablas volcadas
--

--
-- Indices de la tabla `asignaciones`
--
ALTER TABLE `asignaciones`
  ADD PRIMARY KEY (`id_asignacion`),
  ADD KEY `fk_asig_rep` (`id_reporte`),
  ADD KEY `idx_asig_tecnico_estado` (`id_tecnico`,`estado_asignacion`);

--
-- Indices de la tabla `categorias`
--
ALTER TABLE `categorias`
  ADD PRIMARY KEY (`id_categoria`),
  ADD UNIQUE KEY `nombre` (`nombre`);

--
-- Indices de la tabla `evidencias`
--
ALTER TABLE `evidencias`
  ADD PRIMARY KEY (`id_evidencia`),
  ADD KEY `fk_evi_rep` (`id_reporte`);

--
-- Indices de la tabla `historial_estados`
--
ALTER TABLE `historial_estados`
  ADD PRIMARY KEY (`id_historial`),
  ADD KEY `fk_hist_rep` (`id_reporte`);

--
-- Indices de la tabla `prioridades`
--
ALTER TABLE `prioridades`
  ADD PRIMARY KEY (`id_prioridad`),
  ADD UNIQUE KEY `nombre` (`nombre`);

--
-- Indices de la tabla `reportes`
--
ALTER TABLE `reportes`
  ADD PRIMARY KEY (`id_reporte`),
  ADD KEY `fk_rep_user` (`id_reporta`),
  ADD KEY `idx_rep_estado` (`estado`),
  ADD KEY `idx_rep_cat` (`id_categoria`),
  ADD KEY `idx_rep_pri` (`id_prioridad`),
  ADD KEY `idx_rep_geo` (`lat`,`lon`);

--
-- Indices de la tabla `usuarios`
--
ALTER TABLE `usuarios`
  ADD PRIMARY KEY (`id_usuario`),
  ADD UNIQUE KEY `email` (`email`);

--
-- AUTO_INCREMENT de las tablas volcadas
--

--
-- AUTO_INCREMENT de la tabla `asignaciones`
--
ALTER TABLE `asignaciones`
  MODIFY `id_asignacion` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT de la tabla `categorias`
--
ALTER TABLE `categorias`
  MODIFY `id_categoria` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT de la tabla `evidencias`
--
ALTER TABLE `evidencias`
  MODIFY `id_evidencia` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `historial_estados`
--
ALTER TABLE `historial_estados`
  MODIFY `id_historial` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT de la tabla `prioridades`
--
ALTER TABLE `prioridades`
  MODIFY `id_prioridad` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT de la tabla `reportes`
--
ALTER TABLE `reportes`
  MODIFY `id_reporte` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT de la tabla `usuarios`
--
ALTER TABLE `usuarios`
  MODIFY `id_usuario` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- Restricciones para tablas volcadas
--

--
-- Filtros para la tabla `asignaciones`
--
ALTER TABLE `asignaciones`
  ADD CONSTRAINT `fk_asig_rep` FOREIGN KEY (`id_reporte`) REFERENCES `reportes` (`id_reporte`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_asig_tec` FOREIGN KEY (`id_tecnico`) REFERENCES `usuarios` (`id_usuario`);

--
-- Filtros para la tabla `evidencias`
--
ALTER TABLE `evidencias`
  ADD CONSTRAINT `fk_evi_rep` FOREIGN KEY (`id_reporte`) REFERENCES `reportes` (`id_reporte`) ON DELETE CASCADE;

--
-- Filtros para la tabla `historial_estados`
--
ALTER TABLE `historial_estados`
  ADD CONSTRAINT `fk_hist_rep` FOREIGN KEY (`id_reporte`) REFERENCES `reportes` (`id_reporte`) ON DELETE CASCADE;

--
-- Filtros para la tabla `reportes`
--
ALTER TABLE `reportes`
  ADD CONSTRAINT `fk_rep_cat` FOREIGN KEY (`id_categoria`) REFERENCES `categorias` (`id_categoria`),
  ADD CONSTRAINT `fk_rep_pri` FOREIGN KEY (`id_prioridad`) REFERENCES `prioridades` (`id_prioridad`),
  ADD CONSTRAINT `fk_rep_user` FOREIGN KEY (`id_reporta`) REFERENCES `usuarios` (`id_usuario`);
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
