/* Pregunta 4 — Análisis de tiempos por etapa del proceso  [Nivel: Avanzado]

Descompón el tiempo total del ciclo en las tres etapas del proceso y calcula para cada categoría:
•	Tiempo promedio en Etapa 1: Validación de Datos (fecha_validacion_datos - fecha_solicitud)
•	Tiempo promedio en Etapa 2: Revisión de Calidad (fecha_revision_calidad - fecha_validacion_datos)
•	Tiempo promedio en Etapa 3: Aprobación Regulatoria (fecha_aprobacion_regulatoria - fecha_revision_calidad) — considera solo las solicitudes que pasaron por esta etapa
•	Tiempo promedio total (fecha_cierre - fecha_solicitud)
•	Etapa más lenta (la que tiene mayor promedio) — identifícala con un CASE WHEN

Utiliza CTEs para calcular cada etapa de forma independiente antes de unirlas.

*/

WITH etapa1 AS (
    SELECT
        id_categoria,
        ROUND(AVG(DATE_DIFF(fecha_validacion_datos, fecha_solicitud, DAY)), 2) AS promedio_etapa1
    FROM data_maestra.solicitudes_material
    WHERE fecha_validacion_datos IS NOT NULL
        AND fecha_solicitud IS NOT NULL
    GROUP BY id_categoria
),
etapa2 AS (
    SELECT
        id_categoria,
        ROUND(AVG(DATE_DIFF(fecha_revision_calidad, fecha_validacion_datos, DAY)), 2) AS promedio_etapa2
    FROM data_maestra.solicitudes_material
    WHERE fecha_revision_calidad IS NOT NULL
        AND fecha_validacion_datos IS NOT NULL
    GROUP BY id_categoria
),
etapa3 AS (
    SELECT
        id_categoria,
        ROUND(AVG(DATE_DIFF(fecha_aprobacion_regulatoria, fecha_revision_calidad, DAY)), 2) AS promedio_etapa3
    FROM data_maestra.solicitudes_material
    WHERE fecha_aprobacion_regulatoria IS NOT NULL
        AND fecha_revision_calidad IS NOT NULL
    GROUP BY id_categoria
),
total AS (
    SELECT
        id_categoria,
        ROUND(AVG(DATE_DIFF(fecha_cierre, fecha_solicitud, DAY)), 2) AS promedio_total
    FROM data_maestra.solicitudes_material
    WHERE fecha_cierre IS NOT NULL
        AND fecha_solicitud IS NOT NULL
    GROUP BY id_categoria
)
SELECT
    e1.id_categoria,
    e1.promedio_etapa1,
    e2.promedio_etapa2,
    e3.promedio_etapa3,
    t.promedio_total,
    CASE
        WHEN COALESCE(e1.promedio_etapa1, -1) >= COALESCE(e2.promedio_etapa2, -1)
            AND COALESCE(e1.promedio_etapa1, -1) >= COALESCE(e3.promedio_etapa3, -1)
        THEN 'ETAPA 1'
        WHEN COALESCE(e2.promedio_etapa2, -1) >= COALESCE(e1.promedio_etapa1, -1)
            AND COALESCE(e2.promedio_etapa2, -1) >= COALESCE(e3.promedio_etapa3, -1)
        THEN 'ETAPA 2'
        WHEN COALESCE(e3.promedio_etapa3, -1) >= COALESCE(e2.promedio_etapa2, -1)
            AND COALESCE(e3.promedio_etapa3, -1) >= COALESCE(e1.promedio_etapa1, -1)
        THEN 'ETAPA 3'
        ELSE 'DATOS INSUFICIENTES'
    END AS etapa_mas_lenta
FROM etapa1 e1
LEFT JOIN etapa2 e2 ON e1.id_categoria = e2.id_categoria
LEFT JOIN etapa3 e3 ON e1.id_categoria = e3.id_categoria
LEFT JOIN total t ON e1.id_categoria = t.id_categoria
