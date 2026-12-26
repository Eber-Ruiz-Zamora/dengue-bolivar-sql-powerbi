-- =====================================================================
-- PROYECTO: Dengue en Bolívar · Indicadores de vigilancia en salud pública
-- ARCHIVO:  01_crear_base_datos.sql
-- QUÉ HACE: crea la base de datos dengue_bolivar y sus 3 tablas, vacías.
-- AUTOR:    Eber Ruiz Zamora
-- FUENTES:  SIVIGILA (INS), evento 210 · DANE, proyecciones municipales
-- =====================================================================

-- 1. Crear la base de datos (si ya existe, no hace nada)
--    utf8mb4 permite tildes y ñ (Bolívar, Montería, Peñón...)
CREATE DATABASE IF NOT EXISTS dengue_bolivar
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_spanish_ci;

-- 2. Decirle a MySQL que trabaje DENTRO de esa base de datos
USE dengue_bolivar;

-- ---------------------------------------------------------------------
-- 3. Tabla MUNICIPIOS: un municipio por fila
--    PK = cod_municipio (código DANE de 5 dígitos, como TEXTO)
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS municipios (
  cod_municipio        CHAR(5)      NOT NULL,  -- ej: 13001 (Cartagena)
  nombre_municipio     VARCHAR(60)  NOT NULL,  -- ej: Cartagena de Indias
  cod_departamento     CHAR(2)      NOT NULL,  -- ej: 13 (Bolívar)
  nombre_departamento  VARCHAR(40)  NOT NULL,  -- ej: Bolívar
  PRIMARY KEY (cod_municipio)
);

-- ---------------------------------------------------------------------
-- 4. Tabla CASOS_DENGUE: un caso notificado por fila
--    PK = id_caso (lo numera MySQL solo, con AUTO_INCREMENT)
--    FK = cod_municipio (municipio de RESIDENCIA del paciente)
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS casos_dengue (
  id_caso                INT          NOT NULL AUTO_INCREMENT,
  cod_municipio          CHAR(5)      NOT NULL,  -- residencia
  anio                   SMALLINT     NOT NULL,  -- 2024 o 2025
  semana                 TINYINT      NOT NULL,  -- semana epidemiológica 1 a 53
  edad_anios             TINYINT      NULL,      -- edad ya convertida a años (bebés = 0)
  sexo                   CHAR(1)      NULL,      -- F o M
  area                   TINYINT      NULL,      -- 1 cabecera, 2 centro poblado, 3 rural disperso
  tipo_seguridad_social  CHAR(1)      NULL,      -- C contributivo, S subsidiado, etc.
  hospitalizado          TINYINT      NULL,      -- 1 sí, 2 no
  condicion_final        TINYINT      NULL,      -- 1 vivo, 2 muerto
  tipo_caso              VARCHAR(40)  NULL,      -- Probable / Confirmado por laboratorio / Confirmado por nexo
  PRIMARY KEY (id_caso),
  -- La FK: cada caso debe apuntar a un municipio que exista en la tabla municipios
  CONSTRAINT fk_casos_municipio
    FOREIGN KEY (cod_municipio) REFERENCES municipios (cod_municipio)
);

-- ---------------------------------------------------------------------
-- 5. Tabla POBLACION: habitantes por municipio, año, sexo y edad
--    PK COMPUESTA = municipio + año + sexo + edad (juntos no se repiten)
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS poblacion (
  cod_municipio  CHAR(5)   NOT NULL,
  anio           SMALLINT  NOT NULL,
  sexo           CHAR(1)   NOT NULL,  -- F o M
  edad           TINYINT   NOT NULL,  -- 0 a 100 (100 = "100 años y más")
  habitantes     INT       NOT NULL,
  PRIMARY KEY (cod_municipio, anio, sexo, edad),
  CONSTRAINT fk_poblacion_municipio
    FOREIGN KEY (cod_municipio) REFERENCES municipios (cod_municipio)
);

-- 6. Comprobar: mostrar las tablas creadas
SHOW TABLES;


