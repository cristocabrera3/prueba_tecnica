/* Pregunta 3 — Ranking de aprobadores por desempeño  [Nivel: Medio-Avanzado]

Construye un ranking de aprobadores usando ROW_NUMBER() (y opcionalmente DENSE_RANK()) basado en el % de solicitudes aprobadas sobre el total que gestionaron. Para cada aprobador muestra:
•	Nombre del aprobador y su área
•	Total de solicitudes gestionadas
•	Aprobadas / Rechazadas
•	% aprobación
•	Promedio de días de ciclo de sus solicitudes
•	ROW_NUMBER() particionado por área del aprobador, ordenado por % aprobación DESC

*/

SELECT
    u.nombre_completo,
    u.area,
    COUNT(*) AS total_solicitudes_gestionadas,
    SUM(CASE WHEN s.estado = 'Aprobado' THEN 1 ELSE 0 END) AS total_aprobados,
    COUNTIF(s.estado = 'Rechazado') AS total_rechazados,
    ROUND(SUM(CASE WHEN s.estado = 'Aprobado' THEN 1 ELSE 0 END) / COUNT(*) * 100 , 2) AS porcentaje_aprobacion,
    ROUND(AVG(s.dias_ciclo), 2) AS promedio_dias_ciclo,
    ROW_NUMBER() OVER (PARTITION BY u.area ORDER BY ROUND(SUM(CASE WHEN s.estado = 'Aprobado' THEN 1 ELSE 0 END) / COUNT(*) * 100 , 2) DESC) AS ranking_por_area
FROM data_maestra.solicitudes_material s
INNER JOIN data_maestra.usuarios u
    ON s.id_solicitante = u.id_usuario
WHERE s.estado IN ('Aprobado', 'Rechazado')
GROUP BY u.nombre_completo, u.area
ORDER BY u.area, ranking_por_area ASC