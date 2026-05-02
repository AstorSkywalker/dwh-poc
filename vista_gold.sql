CREATE OR REPLACE VIEW vw_gold_censo_electoral AS
SELECT
    e.codigo_eleccion,
    e.nombre_eleccion,
    e.tipo_eleccion,
    e.fecha_eleccion,

    d.codigo_departamento,
    d.nombre_departamento,

    c.dni,
    c.nombre_completo,
    c.sexo,
    c.fecha_nacimiento,

    f.habilitado,
    f.voto_confirmado,
    CASE 
        WHEN f.voto_confirmado = 1 THEN 'VOTO CONFIRMADO'
        WHEN f.voto_confirmado = 0 THEN 'NO VOTO CONFIRMADO'
        ELSE 'SIN INFORMACION'
    END AS estado_voto_confirmado,

    f.fuente_voto,
    f.fecha_carga
FROM fact_censo_electoral f
JOIN dim_eleccion e 
    ON e.id_eleccion = f.id_eleccion
JOIN dim_departamento d 
    ON d.id_departamento = f.id_departamento
JOIN dim_ciudadano c 
    ON c.id_ciudadano = f.id_ciudadano;

    