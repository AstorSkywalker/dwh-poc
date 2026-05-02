# dwh-poc

Dashboard web estatico para visualizar un POC (prueba de concepto) de data warehouse del censo electoral por departamento en Honduras.

## Publicacion

Aplicacion publicada en GitHub Pages:

https://astorskywalker.github.io/dwh-poc/

> Nota: el enlace queda activo despues de crear el repositorio `AstorSkywalker/dwh-poc`, subir el proyecto y habilitar GitHub Pages desde la rama `main` en la carpeta raiz.

## Que incluye

- `index.html`: dashboard interactivo con filtros, KPIs, ranking, graficos Chart.js y cartograma por departamento.
- `data.csv`: dataset agregado que alimenta el dashboard.
- `consultas.sql`: consultas analiticas para obtener y comparar ciudadanos habilitados por eleccion.
- `vista_gold.sql`: vista gold del modelo dimensional.
- `sql/01_ddl.sql`: DDL base para tablas dimensionales, fact table, mart agregado y vista gold.
- `sql/02_demo_data.sql`: datos demo agregados para cargar el mart del dashboard.

## Como ejecutar localmente

Por restricciones del navegador al cargar archivos CSV, conviene levantar un servidor local desde la carpeta del proyecto:

```bash
python -m http.server 8000
```

Luego abrir:

```text
http://localhost:8000/
```

## Modelo de datos

El POC (prueba de concepto) usa un modelo dimensional simple:

- `dim_eleccion`: catalogo de elecciones.
- `dim_departamento`: catalogo de departamentos.
- `dim_ciudadano`: dimension de ciudadanos para escenarios detallados.
- `fact_censo_electoral`: tabla de hechos con habilitacion y voto confirmado.
- `vw_gold_censo_electoral`: vista gold para consumo analitico.
- `mart_censo_departamento`: resumen agregado por departamento y eleccion para el dashboard.

## Carga demo

Ejecutar los scripts en orden:

```sql
\i sql/01_ddl.sql
\i sql/02_demo_data.sql
```

El archivo `data.csv` contiene la misma granularidad que `mart_censo_departamento`, por lo que puede usarse directamente por el dashboard o como fuente externa para un proceso ETL.

## Publicar en GitHub Pages

1. Crear el repositorio publico `dwh-poc`.
2. Subir el contenido de este proyecto a la rama `main`.
3. En GitHub, ir a `Settings > Pages`.
4. Seleccionar `Deploy from a branch`.
5. Elegir `main` y `/ (root)`.
6. Guardar la configuracion.
