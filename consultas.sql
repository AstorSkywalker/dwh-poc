-- Consulta para obtener el número de ciudadanos habilitados por departamento y elección
SELECT
    e.codigo_eleccion,
    e.nombre_eleccion,
    d.codigo_departamento,
    d.nombre_departamento,
    COUNT(*) AS ciudadanos_habilitados
FROM fact_censo_electoral f
JOIN dim_eleccion e 
    ON e.id_eleccion = f.id_eleccion
JOIN dim_departamento d 
    ON d.id_departamento = f.id_departamento
WHERE f.habilitado = 1
GROUP BY
    e.codigo_eleccion,
    e.nombre_eleccion,
    d.codigo_departamento,
    d.nombre_departamento
ORDER BY
    e.codigo_eleccion,
    d.codigo_departamento;


-- Consulta para comparar el número de ciudadanos habilitados por departamento entre elecciones utilizando la vista vw_gold_censo_electoral
WITH censo AS (
    SELECT
        e.codigo_eleccion,
        e.nombre_eleccion,
        e.fecha_eleccion,
        d.codigo_departamento,
        d.nombre_departamento,
        COUNT(*) AS ciudadanos_habilitados
    FROM fact_censo_electoral f
    JOIN dim_eleccion e 
        ON e.id_eleccion = f.id_eleccion
    JOIN dim_departamento d 
        ON d.id_departamento = f.id_departamento
    WHERE f.habilitado = 1
    GROUP BY
        e.codigo_eleccion,
        e.nombre_eleccion,
        e.fecha_eleccion,
        d.codigo_departamento,
        d.nombre_departamento
),
comparativo AS (
    SELECT
        c.*,
        LAG(ciudadanos_habilitados) OVER (
            PARTITION BY codigo_departamento
            ORDER BY fecha_eleccion
        ) AS ciudadanos_eleccion_anterior
    FROM censo c
)
SELECT
    codigo_departamento,
    nombre_departamento,
    codigo_eleccion,
    nombre_eleccion,
    ciudadanos_habilitados,
    ciudadanos_eleccion_anterior,

    ciudadanos_habilitados - ciudadanos_eleccion_anterior AS diferencia_absoluta,

    ROUND(
        (ciudadanos_habilitados - ciudadanos_eleccion_anterior) * 100 /
        NULLIF(ciudadanos_eleccion_anterior, 0),
        2
    ) AS variacion_porcentual,

    CASE
        WHEN ciudadanos_eleccion_anterior IS NULL THEN 'SIN COMPARACION'
        WHEN ciudadanos_habilitados > ciudadanos_eleccion_anterior THEN 'SUBIO'
        WHEN ciudadanos_habilitados < ciudadanos_eleccion_anterior THEN 'BAJO'
        ELSE 'IGUAL'
    END AS tendencia
FROM comparativo
ORDER BY
    codigo_departamento,
    fecha_eleccion;    