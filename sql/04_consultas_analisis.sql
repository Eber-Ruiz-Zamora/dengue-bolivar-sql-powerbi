use dengue_bolivar;

-- P1. Top 10 de municipios por número de casos (2024 y 2025 juntos)
SELECT m.nombre_municipio,
       COUNT(*) AS casos
FROM casos_dengue AS c
JOIN municipios AS m
   ON m.cod_municipio= c.cod_municipio
GROUP BY m.nombre_municipio
ORDER BY casos DESC
LIMIT 10;


-- P2. Casos por municipio: 2024 y 2025 lado a lado
SELECT m.nombre_municipio,
       SUM(CASE WHEN c.anio = 2024 THEN 1 ELSE 0 END) AS casos_2024,
       SUM(CASE WHEN c.anio = 2025 THEN 1 ELSE 0 END) AS casos_2025
FROM casos_dengue AS c
JOIN municipios AS m
  ON m.cod_municipio = c.cod_municipio
GROUP BY m.nombre_municipio
ORDER BY casos_2025 DESC
LIMIT 10;



-- P3. Municipios donde los casos AUMENTARON de 2024 a 2025
SELECT m.nombre_municipio,
       SUM(CASE WHEN c.anio = 2024 THEN 1 ELSE 0 END) AS casos_2024,
       SUM(CASE WHEN c.anio = 2025 THEN 1 ELSE 0 END) AS casos_2025
FROM casos_dengue AS c
JOIN municipios AS m
  ON m.cod_municipio = c.cod_municipio
GROUP BY m.nombre_municipio
HAVING casos_2025 > casos_2024
ORDER BY casos_2025 - casos_2024 DESC;


-- P4. Casos por grupo de edad y año
SELECT CASE
         WHEN edad_anios BETWEEN 0  AND 4  THEN '1. 0 a 4 años'
         WHEN edad_anios BETWEEN 5  AND 14 THEN '2. 5 a 14 años'
         WHEN edad_anios BETWEEN 15 AND 29 THEN '3. 15 a 29 años'
         WHEN edad_anios BETWEEN 30 AND 59 THEN '4. 30 a 59 años'
         ELSE '5. 60 años y más'
       END AS grupo_edad,
       SUM(CASE WHEN anio = 2024 THEN 1 ELSE 0 END) AS casos_2024,
       SUM(CASE WHEN anio = 2025 THEN 1 ELSE 0 END) AS casos_2025
FROM casos_dengue
GROUP BY grupo_edad
ORDER BY grupo_edad;

-- P5. Curva epidémica: casos por semana epidemiológica y año
SELECT semana,
       SUM(CASE WHEN anio = 2024 THEN 1 ELSE 0 END) AS casos_2024,
       SUM(CASE WHEN anio = 2025 THEN 1 ELSE 0 END) AS casos_2025
FROM casos_dengue
GROUP BY semana
ORDER BY semana;

-- P6. Indicadores de gravedad por año
SELECT anio,
       COUNT(*) AS casos,
       SUM(CASE WHEN hospitalizado = 1 THEN 1 ELSE 0 END) AS hospitalizados,
       ROUND(100 * SUM(CASE WHEN hospitalizado = 1 THEN 1 ELSE 0 END) / COUNT(*), 1) AS pct_hospitalizados,
       SUM(CASE WHEN condicion_final = 2 THEN 1 ELSE 0 END) AS muertes
FROM casos_dengue
GROUP BY anio;
