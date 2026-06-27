/* Pregunta 5 — Detección de solicitudes duplicadas o anómalas  [Nivel: Avanzado]

Usando la tabla log_cambios_estado, identifica solicitudes que presentaron anomalías en su flujo. Una anomalía se define como:
•	Una solicitud que regresó a una etapa anterior (el mismo estado aparece más de una vez en el log para la misma solicitud), O
•	Una solicitud que tardó más del doble del SLA de su categoría

Para las solicitudes anómalas muestra: id_solicitud, categoría, estado final, días de ciclo, SLA aplicable y el motivo de la anomalía ('Flujo irregular', 'Excede 2x SLA' o 'Ambas'). Usa CTEs y ROW_NUMBER si lo consideras necesario.

*/

WITH estados_repetidos AS (
    SELECT
        id_solicitud,
        estado_etapa,
        COUNT(*) AS veces_estado
    FROM data_maestra.log_cambios_estado
    GROUP BY 1, 2
    HAVING COUNT(*) > 1
),
flujo_irregular AS (
    SELECT DISTINCT
        id_solicitud,
        TRUE as es_irregular
    FROM estados_repetidos
),
excede_sla AS (
    SELECT
        id_solicitud,
        TRUE as excede_2x_sla
    FROM data_maestra.solicitudes_material
    WHERE dias_ciclo > 2 * sla_dias
),
base_anomalias AS (
    SELECT
        s.id_solicitud,
        s.id_categoria,
        c.categoria,
        s.estado as estado_final,
        s.dias_ciclo,
        s.sla_dias,
        IF(f.id_solicitud IS NOT NULL, TRUE, FALSE) as es_irregular,
        IF(e.id_solicitud IS NOT NULL, TRUE, FALSE) as excede_2x_sla
    FROM data_maestra.solicitudes_material s
    INNER JOIN data_maestra.categorias c
        ON s.id_categoria = c.id_categoria
    LEFT JOIN flujo_irregular f
        ON s.id_solicitud = f.id_solicitud
    LEFT JOIN excede_sla e
        ON s.id_solicitud = e.id_solicitud
)
SELECT 
    id_solicitud,
    id_categoria,
    categoria,
    estado_final,
    dias_ciclo,
    sla_dias,
    CASE
        WHEN es_irregular = TRUE
            AND excede_2x_sla = TRUE
        THEN 'Ambas'
        WHEN es_irregular = TRUE
        THEN 'Flujo irregular'
        WHEN excede_2x_sla = TRUE
        THEN 'Excede 2x SLA'
    END as motivo_anomalia
FROM base_anomalias
WHERE es_irregular = TRUE
    OR excede_2x_sla = TRUE
ORDER BY motivo_anomalia, id_solicitud
