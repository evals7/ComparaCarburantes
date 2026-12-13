CREATE DATABASE IF NOT EXISTS `comparacarburantes`
  DEFAULT CHARACTER SET utf8mb4
  COLLATE utf8mb4_general_ci;

USE `comparacarburantes`;

-- 1. Ubicaciones (normalizada por comunidad, provincia y localidad)
CREATE TABLE `ubicaciones` (
  `id_ubicacion` INT NOT NULL AUTO_INCREMENT,
  `comunidad` VARCHAR(100) NOT NULL,
  `provincia` VARCHAR(100) NOT NULL,
  `localidad` VARCHAR(100) NOT NULL,
  PRIMARY KEY (`id_ubicacion`),
  UNIQUE KEY `unique_geo` (`comunidad`, `provincia`, `localidad`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- 2. Estaciones de servicio (incluye identificador externo del MITECO para UPSERT estable)
CREATE TABLE `estaciones_servicio` (
  `id_estacion` INT NOT NULL AUTO_INCREMENT,
  `id_externo_miteco` VARCHAR(50) NOT NULL,
  `rotulo` VARCHAR(100) NOT NULL,
  `direccion` VARCHAR(255) NOT NULL,
  `horario` VARCHAR(150) DEFAULT NULL,
  `coordenadas` POINT NOT NULL,
  `id_ubicacion` INT NOT NULL,
  `fecha_actualizacion` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id_estacion`),
  UNIQUE KEY `unique_id_externo_miteco` (`id_externo_miteco`),
  SPATIAL KEY `idx_coordenadas` (`coordenadas`),
  KEY `idx_estacion_ubicacion` (`id_ubicacion`),
  CONSTRAINT `fk_estacion_ubicacion`
    FOREIGN KEY (`id_ubicacion`) REFERENCES `ubicaciones` (`id_ubicacion`)
    ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- 3. Tipos de combustible
CREATE TABLE `tipos_combustible` (
  `id_tipo` INT NOT NULL AUTO_INCREMENT,
  `nombre` VARCHAR(50) NOT NULL,
  PRIMARY KEY (`id_tipo`),
  UNIQUE KEY `unique_nombre_combustible` (`nombre`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- 4. Precios vigentes por estación y tipo de combustible (UPSERT por PK compuesta)
CREATE TABLE `precios_combustible` (
  `id_estacion` INT NOT NULL,
  `id_tipo` INT NOT NULL,
  `precio_litro` DECIMAL(5,3) NOT NULL,
  `fecha_actualizacion` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id_estacion`, `id_tipo`),
  KEY `idx_precio_tipo` (`id_tipo`),
  CONSTRAINT `fk_precio_estacion`
    FOREIGN KEY (`id_estacion`) REFERENCES `estaciones_servicio` (`id_estacion`)
    ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_precio_tipo`
    FOREIGN KEY (`id_tipo`) REFERENCES `tipos_combustible` (`id_tipo`)
    ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- 5. Reseñas y puntuaciones de 1 a 5 estrellas
CREATE TABLE `resenas` (
  `id_resena` INT NOT NULL AUTO_INCREMENT,
  `id_estacion` INT NOT NULL,
  `autor` VARCHAR(80) NOT NULL DEFAULT 'Usuario',
  `puntuacion` TINYINT UNSIGNED NOT NULL,
  `comentario` TEXT DEFAULT NULL,
  `fecha_creacion` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id_resena`),
  KEY `idx_resena_estacion` (`id_estacion`),
  KEY `idx_resena_fecha` (`fecha_creacion`),
  CONSTRAINT `fk_resena_estacion`
    FOREIGN KEY (`id_estacion`) REFERENCES `estaciones_servicio` (`id_estacion`)
    ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `chk_puntuacion_rango`
    CHECK (`puntuacion` BETWEEN 1 AND 5)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

