SELECT * FROM dengue_bolivar.municipios;
SELECT count(*) FROM dengue_bolivar.poblacion;


SELECT nombre_municipio AS antes,
       CONVERT(CAST(CONVERT(nombre_municipio USING latin1) AS BINARY) USING utf8mb4) AS despues
FROM dengue_bolivar.municipios;


UPDATE dengue_bolivar.municipios
SET nombre_municipio    = CONVERT(CAST(CONVERT(nombre_municipio    USING latin1) AS BINARY) USING utf8mb4),
    nombre_departamento = CONVERT(CAST(CONVERT(nombre_departamento USING latin1) AS BINARY) USING utf8mb4)
WHERE cod_municipio LIKE '13%';


SELECT SUM(habitantes)
FROM dengue_bolivar.poblacion
WHERE cod_municipio = '13001' AND anio = 2024;