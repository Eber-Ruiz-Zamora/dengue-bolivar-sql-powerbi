USE dengue_bolivar;
-- T1. Habitantes por municipio y año
SELECT cod_municipio,
       anio,
       SUM(habitantes) AS habitantes
FROM poblacion
GROUP BY cod_municipio, anio
ORDER BY habitantes DESC
LIMIT 5;

-- T2. Tasa de dengue por 100.000 habitantes, por municipio (2025)
WITH casos AS (                                  -- Paso 1: casos por municipio y año
    SELECT cod_municipio, anio, COUNT(*) AS casos
    FROM casos_dengue
    GROUP BY cod_municipio, anio
),
pob AS (                                         -- Paso 2: habitantes por municipio y año
    SELECT cod_municipio, anio, SUM(habitantes) AS habitantes
    FROM poblacion
    GROUP BY cod_municipio, anio
)
SELECT m.nombre_municipio,                       -- Paso 3: unir los dos y calcular la tasa
       p.anio,
       COALESCE(c.casos, 0) AS casos,
       p.habitantes,
       ROUND(100000 * COALESCE(c.casos, 0) / p.habitantes, 1) AS tasa_x_100mil
FROM pob AS p
JOIN municipios AS m
  ON m.cod_municipio = p.cod_municipio
LEFT JOIN casos AS c
  ON c.cod_municipio = p.cod_municipio
 AND c.anio = p.anio
WHERE p.anio = 2025
ORDER BY tasa_x_100mil DESC
LIMIT 10;

-- T3. Top 5 de tasa en cada año, con funciones de ventana
WITH casos AS (
    SELECT cod_municipio, anio, COUNT(*) AS casos
    FROM casos_dengue
    GROUP BY cod_municipio, anio
),
pob AS (
    SELECT cod_municipio, anio, SUM(habitantes) AS habitantes
    FROM poblacion
    GROUP BY cod_municipio, anio
),
tasas AS (
    SELECT m.nombre_municipio,
           p.anio,
           COALESCE(c.casos, 0) AS casos,
           ROUND(100000 * COALESCE(c.casos, 0) / p.habitantes, 1) AS tasa_x_100mil
    FROM pob AS p
    JOIN municipios AS m ON m.cod_municipio = p.cod_municipio
    LEFT JOIN casos AS c ON c.cod_municipio = p.cod_municipio AND c.anio = p.anio
),
ranking AS (
    SELECT tasas.*,
           RANK() OVER (PARTITION BY anio ORDER BY tasa_x_100mil DESC) AS puesto
    FROM tasas
)
SELECT anio, puesto, nombre_municipio, casos, tasa_x_100mil
FROM ranking
WHERE puesto BETWEEN 1 AND 5
ORDER BY anio, puesto;

-- T4. Tasa por 100.000 habitantes según grupo de edad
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
       c.casos,
       p.habitantes,
       ROUND(100000 * c.casos / p.habitantes, 1) AS tasa_x_100mil
FROM pob AS p
JOIN casos AS c
  ON c.anio = p.anio
 AND c.grupo_edad = p.grupo_edad
ORDER BY p.anio, p.grupo_edad;

