# Dengue en Bolívar 2024–2025 · SQL + Power BI

Análisis de los casos de dengue notificados en el departamento de Bolívar (Colombia) durante 2024 y 2025: **dónde** está el mayor riesgo, **cuándo** aumentan los casos y **a quién** afectan más.

![Dashboard general](docs/dashboard-general.png)

---

## La pregunta del proyecto

> ¿Qué municipios de Bolívar tienen más casos de dengue por cada 100.000 habitantes, en qué semanas aumentan y qué grupos de edad son los más afectados?

## Hallazgos principales

| # | Hallazgo |
|---|---|
| 1 | Se notificaron **24.466 casos** en los dos años: 12.904 en 2024 y 11.562 en 2025 (**−10,4 %**). |
| 2 | **Contar casos no basta.** Cartagena concentra el 54,5 % de los casos, pero por tamaño de población no es la más afectada. Con la **tasa por 100.000 habitantes**, los primeros puestos son municipios pequeños: **Tiquisio** (2.605,9) y **Santa Rosa del Sur** (2.279,8) en 2024, y **San Pablo** (1.219,3) en 2025. |
| 3 | **Un total puede esconder lo que pasa adentro.** Aunque Bolívar bajó 10,4 %, **San Pablo** pasó de 59 a 356 casos (**+503,4 %**) y el aumento se concentró en el **sur de Bolívar** (Simití, Santa Rosa del Sur, Morales, Río Viejo, entre otros). |
| 4 | **Una sola ola entre noviembre de 2024 y febrero de 2025**: pico en la semana epidemiológica 50 de 2024 (606 casos) y en la semana 5 de 2025 (619 casos). |
| 5 | Los **niños de 5 a 14 años** tienen la tasa más alta en los dos años (1.491,3 en 2024 y 1.311,0 en 2025), unas **8 veces** la de los adultos de 30 a 59 años. |
| 6 | El **32,8 %** de los casos fue hospitalizado (37,3 % en 2024 y 27,7 % en 2025). En **Río Viejo** la proporción llega al **64,1 %**, el doble del departamento. |

![Dashboard filtrado: San Pablo 2025](docs/dashboard-san-pablo-2025.png)

## Fuentes de datos

| Fuente | Qué aporta |
|---|---|
| **SIVIGILA – Instituto Nacional de Salud (INS)** | Microdatos del evento 210 (dengue), años 2024 y 2025. Sin datos personales identificables. |
| **DANE** | Proyecciones de población municipal por sexo y edad (base censo 2018), para calcular las tasas. |

Los archivos originales **no se incluyen** en el repositorio por su tamaño (el de 2024 pesa cerca de 200 MB). Se descargan desde los portales del INS y del DANE.

## Herramientas

- **Excel + Power Query**: limpieza, conservación de los códigos DANE con ceros a la izquierda, anulación de dinamización de la población y unión de los dos años.
- **MySQL 8**: base de datos normalizada, carga con `LOAD DATA INFILE`, consultas con `JOIN`, `GROUP BY`, `HAVING`, `CASE`, CTE, funciones de ventana (`RANK`), vistas y procedimiento almacenado.
- **Power BI Desktop**: conexión a las vistas de MySQL, modelo estrella, medidas DAX y dashboard interactivo.

## Proceso

```
SIVIGILA + DANE (Excel) → Power Query → CSV → MySQL (tablas, vistas, procedimiento) → Power BI (modelo estrella + DAX) → Dashboard
```

### Base de datos

![Diagrama entidad-relación](docs/diagrama-entidad-relacion.png)

| Tabla | Filas | Contenido |
|---|---|---|
| `municipios` | 46 | Catálogo de municipios de Bolívar (código DANE como llave primaria) |
| `poblacion` | 18.584 | Habitantes por municipio, año, sexo y edad (llave primaria compuesta) |
| `casos_dengue` | 24.466 | Un registro por caso notificado |

Vistas para Power BI: `vw_tasa_municipio`, `vw_tasa_edad`, `vw_casos_semana` y `vw_casos_detalle`. Procedimiento: `sp_top_municipios(anio, top)`.

### Scripts SQL (carpeta `sql`)

| Script | Qué hace |
|---|---|
| `01_crear_base_datos.sql` | Crea la base de datos y las tablas con sus llaves |
| `02_cargar_y_revisar.sql` | Revisa la carga de municipios y población y corrige caracteres mal codificados |
| `03_cargar_casos.sql` | Carga los casos con una tabla de paso (staging) y los valida |
| `04_consultas_analisis.sql` | Preguntas de análisis: top de municipios, años, grupos de edad, semanas y gravedad |
| `05_tasas.sql` | Tasa por 100.000 habitantes con CTE y ranking con `RANK()` |
| `06_vistas_y_procedimientos.sql` | Vistas y procedimiento almacenado (se puede ejecutar varias veces) |

### Modelo y medidas en Power BI

- **Modelo estrella**: dimensiones `municipios` y `Anios` unidas a las tablas de hechos (6 relaciones uno a varios), para que los filtros de año y municipio controlen todo el tablero.
- **Medidas DAX** en una tabla `_Medidas`: Total casos, Hospitalizados, % hospitalizados, Casos 2024, Casos 2025, Variación % y Tasa x 100 mil.
- La tasa se calcula sumando casos y habitantes antes de dividir; nunca se suman tasas.

## Limitaciones

- El evento 210 **no incluye las muertes** (evento 580) ni el **dengue grave** (evento 220); por eso el tablero no muestra mortalidad.
- La tasa por grupo de edad se calcula para **todo Bolívar**: no cambia al filtrar un municipio.
- Los datos de 2025 pueden ajustarse cuando el INS cierre el año epidemiológico.
- Las tasas de municipios muy pequeños cambian mucho con pocos casos.

## Cómo reproducirlo

1. Descargar los microdatos del evento 210 (INS) y las proyecciones de población (DANE).
2. Preparar los CSV con Power Query (`municipios`, `poblacion`, `casos_dengue`).
3. Ejecutar en MySQL los scripts de la carpeta `sql`, en orden del 01 al 06.
4. Abrir `powerbi/dengue_bolivar.pbix` y actualizar la conexión a MySQL (`localhost`, base `dengue_bolivar`).

## Estructura del repositorio

```
dengue-bolivar-sql-powerbi/
├── README.md
├── sql/        Scripts del 01 al 06
├── powerbi/    dengue_bolivar.pbix y tema de colores
└── docs/       Capturas, diagrama y dashboard en PDF
```

## Autor

**Eber Rafael Ruiz Zamora** · Ingeniero de sistemas · Cartagena, Colombia

Portafolio: [eber-ruiz-zamora.github.io](https://eber-ruiz-zamora.github.io)
