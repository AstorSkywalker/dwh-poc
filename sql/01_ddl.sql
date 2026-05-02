-- DDL base para el POC (prueba de concepto) DWH de censo electoral.
-- Sintaxis orientada a PostgreSQL.

DROP VIEW IF EXISTS vw_gold_censo_electoral;
DROP TABLE IF EXISTS mart_censo_departamento;
DROP TABLE IF EXISTS fact_censo_electoral;
DROP TABLE IF EXISTS dim_ciudadano;
DROP TABLE IF EXISTS dim_departamento;
DROP TABLE IF EXISTS dim_eleccion;

CREATE TABLE dim_eleccion (
    id_eleccion INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    codigo_eleccion VARCHAR(20) NOT NULL UNIQUE,
    nombre_eleccion VARCHAR(120) NOT NULL,
    tipo_eleccion VARCHAR(60),
    fecha_eleccion DATE
);

CREATE TABLE dim_departamento (
    id_departamento INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    codigo_departamento VARCHAR(2) NOT NULL UNIQUE,
    nombre_departamento VARCHAR(80) NOT NULL
);

CREATE TABLE dim_ciudadano (
    id_ciudadano INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    dni VARCHAR(20) NOT NULL UNIQUE,
    nombre_completo VARCHAR(160),
    sexo VARCHAR(20),
    fecha_nacimiento DATE
);

CREATE TABLE fact_censo_electoral (
    id_fact_censo BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_eleccion INTEGER NOT NULL REFERENCES dim_eleccion(id_eleccion),
    id_departamento INTEGER NOT NULL REFERENCES dim_departamento(id_departamento),
    id_ciudadano INTEGER NOT NULL REFERENCES dim_ciudadano(id_ciudadano),
    habilitado SMALLINT NOT NULL DEFAULT 1,
    voto_confirmado SMALLINT,
    fuente_voto VARCHAR(80),
    fecha_carga TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_fact_censo UNIQUE (id_eleccion, id_ciudadano)
);

CREATE INDEX ix_fact_censo_eleccion_departamento
    ON fact_censo_electoral (id_eleccion, id_departamento);

CREATE TABLE mart_censo_departamento (
    codigo_departamento VARCHAR(2) NOT NULL,
    nombre_departamento VARCHAR(80) NOT NULL,
    codigo_eleccion VARCHAR(20) NOT NULL,
    nombre_eleccion VARCHAR(120) NOT NULL,
    ciudadanos_habilitados INTEGER NOT NULL,
    ciudadanos_eleccion_anterior INTEGER,
    diferencia_absoluta INTEGER,
    variacion_porcentual NUMERIC(10, 2),
    tendencia VARCHAR(30) NOT NULL,
    PRIMARY KEY (codigo_departamento, codigo_eleccion)
);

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
