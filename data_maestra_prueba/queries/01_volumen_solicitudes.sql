/* Pregunta 1 — Volumen y distribución de solicitudes  [Nivel: Básico-Medio]

Obtén un resumen mensual del año 2024 que muestre, por mes y categoría:
•	Total de solicitudes recibidas
•	Total aprobadas, rechazadas y en proceso
•	Porcentaje de aprobación sobre el total del mes
•	Ordenado por mes ascendente y por total de solicitudes descendente

*/

SELECT 
    EXTRACT(YEAR FROM fecha_solicitud) AS anio,
    EXTRACT(MONTH FROM fecha_solicitud) AS mes,
    id_categoria,
    COUNT(*) AS total_solicitudes,
    SUM(CASE WHEN estado = 'Aprobado' THEN 1 ELSE 0 END) AS total_aprobados,
    COUNTIF(estado = 'Rechazado') AS total_rechazados,
    COUNTIF(estado = 'En Proceso') AS total_en_proceso,
    ROUND(SUM(CASE WHEN estado = 'Aprobado' THEN 1 ELSE 0 END) / COUNT(*) * 100, 2) AS porcentaje_aprobacion
FROM data_maestra.solicitudes_material
WHERE EXTRACT(YEAR FROM fecha_solicitud) = 2024
GROUP BY anio, mes, id_categoria
ORDER BY mes ASC, total_solicitudes DESC
