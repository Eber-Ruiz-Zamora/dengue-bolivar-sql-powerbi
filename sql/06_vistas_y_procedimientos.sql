-- =====================================================================
-- PROYECTO: Dengue en Bolívar · Indicadores de vigilancia en salud pública
-- ARCHIVO:  06_vistas_y_procedimientos.sql
-- QUÉ HACE: guarda dentro de MySQL las consultas de análisis como VISTAS
--           (tablas virtuales que Power BI puede leer) y un PROCEDIMIENTO
--           almacenado para consultar el ranking de cualquier año.
-- AUTOR:    Eber Ruiz Zamora
-- NOTA:     CREATE OR REPLACE = se puede ejecutar varias veces sin error
--           (script idempotente).
-- =====================================================================

USE dengue_bolivar;

-- ---------------------------------------------------------------------
-- VISTA 1. Tasa por 100.000 habitantes por municipio y año
--          Una fila por municipio y año (46 municipios x 2 años = 92)
-- ---------------------------------------------------------------------
CREATE OR REPLACE VIEW vw_tasa_municipio AS
WITH casos AS (
    SELECT cod_municipio, anio, COUNT(*) AS casos
    FROM casos_dengue
    GROUP BY cod_municipio, anio
),
pob AS (
    SELECT cod_municipio, anio, SUM(habitantes) AS habitantes
    FROM poblacion
    GROUP BY cod_municipio, anio
)
SELECT p.cod_municipio,
       m.nombre_municipio,
       p.anio,
       COALESCE(c.casos, 0) AS casos,
       p.habitantes,
       ROUND(100000 * COALESCE(c.casos, 0) / p.habitantes, 1) AS tasa_x_100mil,
       RANK() OVER (PARTITION BY p.anio
                    ORDER BY 100000 * COALESCE(c.casos, 0) / p.habitantes DESC) AS puesto  -- corregido 24-dic: x100000 antes de dividir, para no perder decimales
FROM pob AS p
JOIN municipios AS m ON m.cod_municipio = p.cod_municipio
LEFT JOIN casos AS c ON c.cod_municipio = p.cod_municipio AND c.anio = p.anio;

-- ---------------------------------------------------------------------
-- VISTA 2. Tasa por 100.000 habitantes por grupo de edad y año
-- ---------------------------------------------------------------------
CREATE OR REPLACE VIEW vw_tasa_edad AS
WITH casos AS (
    SELECT anio,
           CASE
             WHEN edad_anios BETWEEN 0  AND 4  THEN '1. 0 a 4 años'
             WHEN edad_anios BETWEEN 5  AND 14 THEN '2. 5 a 14 años'
             WHEN edad_anios BETWEEN 15 AND 29 THEN '3. 15 a 29 años'
             WHEN edad_anios BETWEEN 30 AND 59 THEN '4. 30 a 59 años'
             ELSE '5. 60 años y más'
           END AS grupo_edad,
           COUNT(*) AS casos
    FROM casos_dengue
    GROUP BY anio, grupo_edad
),
pob AS (
    SELECT anio,
           CASE
             WHEN edad BETWEEN 0  AND 4  THEN '1. 0 a 4 años'
             WHEN edad BETWEEN 5  AND 14 THEN '2. 5 a 14 años'
             WHEN edad BETWEEN 15 AND 29 THEN '3. 15 a 29 años'
             WHEN edad BETWEEN 30 AND 59 THEN '4. 30 a 59 años'
             ELSE '5. 60 años y más'
           END AS grupo_edad,
           SUM(habitantes) AS habitantes
    FROM poblacion
    GROUP BY anio, grupo_edad
)
SELECT p.anio,
       p.grupo_edad,
       COALESCE(c.casos, 0) AS casos,
       p.habitantes,
       ROUND(100000 * COALESCE(c.casos, 0) / p.habitantes, 1) AS tasa_x_100mil
FROM pob AS p
LEFT JOIN casos AS c ON c.anio = p.anio AND c.grupo_edad = p.grupo_edad;

-- ---------------------------------------------------------------------
-- VISTA 3. Curva epidémica: casos por año y semana epidemiológica
-- ---------------------------------------------------------------------
CREATE OR REPLACE VIEW vw_casos_semana AS
SELECT anio,
       semana,
       COUNT(*) AS casos,
       SUM(CASE WHEN hospitalizado = 1 THEN 1 ELSE 0 END) AS hospitalizados
FROM casos_dengue
GROUP BY anio, semana;

-- ---------------------------------------------------------------------
-- VISTA 4. Detalle de casos, listo para filtrar en Power BI
--          (cada caso con el nombre de su municipio y su grupo de edad)
-- ---------------------------------------------------------------------
CREATE OR REPLACE VIEW vw_casos_detalle AS
SELECT c.id_caso,
       c.cod_municipio,
       m.nombre_municipio,
       c.anio,
       c.semana,
       c.edad_anios,
       CASE
         WHEN c.edad_anios BETWEEN 0  AND 4  THEN '1. 0 a 4 años'
         WHEN c.edad_anios BETWEEN 5  AND 14 THEN '2. 5 a 14 años'
         WHEN c.edad_anios BETWEEN 15 AND 29 THEN '3. 15 a 29 años'
         WHEN c.edad_anios BETWEEN 30 AND 59 THEN '4. 30 a 59 años'
         ELSE '5. 60 años y más'
       END AS grupo_edad,
       CASE c.sexo WHEN 'F' THEN 'Mujer' WHEN 'M' THEN 'Hombre' END AS sexo,
       CASE c.area WHEN 1 THEN 'Cabecera municipal'
                   WHEN 2 THEN 'Centro poblado'
                   WHEN 3 THEN 'Rural disperso' END AS area,
       CASE c.hospitalizado WHEN 1 THEN 'Sí' WHEN 2 THEN 'No' END AS hospitalizado,
       c.tipo_caso
FROM casos_dengue AS c
JOIN municipios AS m ON m.cod_municipio = c.cod_municipio;

-- Comprobar: deben aparecer las 4 vistas (Table_type = VIEW)
SHOW FULL TABLES WHERE Table_type = 'VIEW';

-- ---------------------------------------------------------------------
-- PROCEDIMIENTO. Top de municipios por tasa para el año que se pida
--   Uso:  CALL sp_top_municipios(2025, 5);
--   DELIMITER cambia el "fin de instrucción" a $$ mientras se crea,
--   porque el procedimiento tiene punto y coma por dentro.
-- ---------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_top_municipios;

DELIMITER $$
CREATE PROCEDURE sp_top_municipios(IN p_anio INT, IN p_top INT)
BEGIN
    SELECT puesto, nombre_municipio, casos, habitantes, tasa_x_100mil
    FROM vw_tasa_municipio
    WHERE anio = p_anio
    ORDER BY puesto
    LIMIT p_top;
END $$
DELIMITER ;

-- Probar el procedimiento
CALL sp_top_municipios(2025, 5);
CALL sp_top_municipios(2024, 10);

-- ---------------------------------------------------------------------
-- LIMPIEZA. La tabla de paso ya cumplió su función
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS stg_casos;
