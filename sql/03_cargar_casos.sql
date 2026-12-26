-- =====================================================================
-- PROYECTO: Dengue en Bolívar · Indicadores de vigilancia en salud pública
-- ARCHIVO:  03_cargar_casos.sql
-- QUÉ HACE: carga los 24.466 casos (casos_dengue.csv) en dos etapas:
--           1) a una tabla de paso (stg_casos), SIN reglas, con LOAD DATA
--           2) revisa la calidad y copia a casos_dengue solo lo válido
-- AUTOR:    Eber Ruiz Zamora
-- =====================================================================

USE dengue_bolivar;


-- ---------------------------------------------------------------------
-- PARTE A. ¿Desde qué carpeta deja MySQL cargar archivos?
--          Copia casos_dengue.csv a la carpeta que muestre este resultado.
-- ---------------------------------------------------------------------
SHOW VARIABLES LIKE 'secure_file_priv';

-- ---------------------------------------------------------------------
-- PARTE B. Tabla de paso (staging): todo como texto y sin llave foránea.
--          Así el archivo carga completo aunque traiga algún dato raro,
--          y los problemas se revisan ANTES de pasar a la tabla final.
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS stg_casos;

CREATE TABLE stg_casos (
  cod_municipio          VARCHAR(10),
  anio                   VARCHAR(10),
  semana                 VARCHAR(10),
  edad_anios             VARCHAR(10),
  sexo                   VARCHAR(10),
  area                   VARCHAR(10),
  tipo_seguridad_social  VARCHAR(10),
  hospitalizado          VARCHAR(10),
  condicion_final        VARCHAR(10),
  tipo_caso              VARCHAR(60)
);

-- ---------------------------------------------------------------------
-- PARTE C. Cargar el CSV completo de una sola vez.
--          ⚠ Si la carpeta de la PARTE A es otra, cambia la ruta.
--            En MySQL la ruta se escribe con barras normales /
-- ---------------------------------------------------------------------
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/casos_dengue.csv'
INTO TABLE stg_casos
CHARACTER SET utf8mb4          -- el archivo es UTF-8: tildes bien desde el inicio
FIELDS TERMINATED BY ';'       -- separador que usó Excel
LINES TERMINATED BY '\r\n'     -- fin de línea de Windows
IGNORE 1 LINES;                -- la primera línea son los títulos

-- ---------------------------------------------------------------------
-- PARTE D. Revisar la calidad antes de pasar a la tabla final
-- ---------------------------------------------------------------------
-- D1. ¿Llegaron todos? Deben ser 24466
SELECT COUNT(*) AS filas_cargadas FROM stg_casos;

-- D2. Casos por año
SELECT anio, COUNT(*) AS casos FROM stg_casos GROUP BY anio;

-- D3. ¿Hay códigos de municipio que NO existen en la tabla municipios?
--     Si sale vacío, perfecto: todos los casos tienen un municipio válido.
SELECT s.cod_municipio, COUNT(*) AS casos
FROM stg_casos AS s
LEFT JOIN municipios AS m ON m.cod_municipio = s.cod_municipio
WHERE m.cod_municipio IS NULL
GROUP BY s.cod_municipio;

-- D4. ¿Cómo llegaron los tipos de caso? (revisar las tildes)
SELECT tipo_caso, COUNT(*) AS casos FROM stg_casos GROUP BY tipo_caso;

-- ---------------------------------------------------------------------
-- PARTE E. Copiar a la tabla final, convirtiendo los tipos.
--          NULLIF(x, '') = si la celda venía vacía, guarda NULL (sin dato)
--          El JOIN con municipios deja pasar solo municipios válidos.
-- ---------------------------------------------------------------------
INSERT INTO casos_dengue
  (cod_municipio, anio, semana, edad_anios, sexo, area,
   tipo_seguridad_social, hospitalizado, condicion_final, tipo_caso)
SELECT s.cod_municipio,
       s.anio,
       s.semana,
       NULLIF(s.edad_anios, ''),
       NULLIF(s.sexo, ''),
       NULLIF(s.area, ''),
       NULLIF(s.tipo_seguridad_social, ''),
       NULLIF(s.hospitalizado, ''),
       NULLIF(s.condicion_final, ''),
       NULLIF(s.tipo_caso, '')
FROM stg_casos AS s
JOIN municipios AS m ON m.cod_municipio = s.cod_municipio;

-- ---------------------------------------------------------------------
-- PARTE F. Comprobar la tabla final
-- ---------------------------------------------------------------------
SELECT COUNT(*) AS casos_en_tabla_final FROM casos_dengue;

SELECT anio, COUNT(*) AS casos FROM casos_dengue GROUP BY anio;
