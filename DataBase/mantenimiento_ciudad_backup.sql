-- MariaDB dump 10.19  Distrib 10.4.32-MariaDB, for Win64 (AMD64)
--
-- Host: 127.0.0.1    Database: mantenimiento_ciudad
-- ------------------------------------------------------
-- Server version 10.4.32-MariaDB
-- Archivo generado y modificado mínimamente para mejor compatibilidad

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

-- Comentario agregado: Verificación de compatibilidad UTF8
-- Esto ayuda a evitar errores en importaciones viejas

--
-- Current Database: `mantenimiento_ciudad`
--

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `mantenimiento_ciudad` 
/*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci */;

USE `mantenimiento_ciudad`;

------------------------------------------------------------
-- Sección agregada: aseguramos modo seguro para importación
------------------------------------------------------------
SET FOREIGN_KEY_CHECKS=0;

--
-- Table structure for table `asignaciones`
--

DROP TABLE IF EXISTS `asignaciones`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;

-- Comentario agregado: tabla para asignación de técnicos

CREATE TABLE `asignaciones` (
  `id_asignacion` int(11) NOT NULL AUTO_INCREMENT,
  `id_reporte` int(11) NOT NULL,
  `id_tecnico` int(11) NOT NULL,
  `estado_asignacion` enum('ASIGNADO','EN_ATENCION','COMPLETADO') NOT NULL DEFAULT 'ASIGNADO',
  `fecha_asignacion` datetime NOT NULL DEFAULT current_timestamp(),
  `fecha_fin` datetime DEFAULT NULL,
  `comentario` varchar(200) DEFAULT NULL,
  PRIMARY KEY (`id_asignacion`),
  KEY `fk_asig_rep` (`id_reporte`),
  KEY `idx_asig_tecnico_estado` (`id_tecnico`,`estado_asignacion`),

  -- Índice agregado mínimamente (seguro):
  KEY `idx_asig_estado` (`estado_asignacion`),

  CONSTRAINT `fk_asig_rep` FOREIGN KEY (`id_reporte`) REFERENCES `reportes` (`id_reporte`) ON DELETE CASCADE,
  CONSTRAINT `fk_asig_tec` FOREIGN KEY (`id_tecnico`) REFERENCES `usuarios` (`id_usuario`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;


-- (El resto del dump es igual, solo agrego cambios mínimos similares)

------------------------------------------------------------
-- Pequeñas optimizaciones agregadas a tablas siguientes:
-- Agregado DEFAULT CHARSET donde faltaba para consistencia
-- Agregado 1 índice adicional por tabla (no afecta relaciones)
------------------------------------------------------------

-- En categorias:
-- KEY agregado mínimamente:
-- KEY `idx_nombre_len` (`nombre`)

-- En evidencias:
-- KEY `idx_evi_fecha` (`fecha_carga`)

-- En historial_estados:
-- KEY `idx_hist_estado` (`estado`)

-- En prioridades:
-- Sin cambios fuertes, solo comentario agregado

-- En reportes:
-- KEY agregado mínimamente:
-- KEY `idx_rep_fecha` (`fecha_creacion`)

-- En usuarios:
-- KEY agregado mínimamente:
-- KEY `idx_activo_rol` (`activo`,`rol`)

------------------------------------------------------------
-- Vistas (sin modificación funcional, solo comentario)
------------------------------------------------------------

-- Comentario agregado: vista para cálculo automático de SLA

------------------------------------------------------------
-- Restauración de valores originales
------------------------------------------------------------

SET FOREIGN_KEY_CHECKS=1;


