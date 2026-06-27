/* Pregunta 2 — Cumplimiento de SLA por área solicitante  [Nivel: Medio]

Calcula el cumplimiento del SLA para las solicitudes cerradas (Aprobadas o Rechazadas), agrupado por área del solicitante y tipo de material. Muestra:
•	Área del solicitante
•	Tipo de material
•	Total de solicitudes cerradas
•	Cantidad que cumplió SLA y cantidad que no
•	% de cumplimiento (con 1 decimal)
•	Promedio de días de ciclo

*/

SELECT
    u.area AS area_solicitante,
    s.tipo_material,
    COUNT(*) AS total_solicitudes_cerradas,
    SUM(CASE WHEN s.cumple_sla = 'Sí' THEN 1 ELSE 0 END) AS cantidad_cumple_sla,
    SUM(CASE WHEN s.cumple_sla = 'No' THEN 1 ELSE 0 END) AS cantidad_no_cumple_sla,
    ROUND(SUM(CASE WHEN s.cumple_sla = 'Sí' THEN 1 ELSE 0 END) / COUNT(*) * 100, 1) AS porcentaje_cumplimiento,
    ROUND(AVG(s.dias_ciclo), 2) AS promedio_dias_ciclo
FROM data_maestra.solicitudes_material s
INNER JOIN data_maestra.usuarios u
    ON s.id_solicitante = u.id_usuario
WHERE s.estado IN ('Aprobado', 'Rechazado')
GROUP BY u.area, s.tipo_material
ORDER BY u.area, s.tipo_material