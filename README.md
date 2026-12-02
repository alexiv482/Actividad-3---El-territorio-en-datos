# Actividad 3 · El territorio en datos

**Bases de Datos · MySQL · Entrega individual en GitHub**

## 1. Datos de la entrega

| | |
|---|---|
| **Estudiante** | Erika Alexandra Estupiñan Valenzuela |
| **Grupo** | **Grupo 04** |
| **Integrantes del grupo** | Estupiñan Valenzuela Erika Alexandra · Vivas Moreno Luygy Ruben · Micolta Garces Jorge Ivan |
| **Base de datos** | `geografia` (carga original del profesor: `data_geografia.sql`) |
| **Motor** | MySQL 8.4.3 Community (Laragon), cliente con `utf8mb4` |
| **Guía de la actividad** | <https://github.com/ProfeLucio/BD-2026-2/tree/main/actividad-3> |

## 2. Contenido de esta carpeta

| Elemento | Qué es |
|---|---|
| [`actividad-3.sql`](./actividad-3.sql) | **Script completo** ejecutado: carga, preguntas 1 a 9 del Grupo 04 y pasos comunes C1 a C9, en el orden de la guía y con un comentario por bloque (`-- Paso común C1`, `-- Pregunta 1`, …). |
| [`data_geografia.sql`](./data_geografia.sql) | Carga original entregada por el profesor, sin modificar. Elimina y recrea la base `geografia`. |
| [`evidencias/`](./evidencias/) | Capturas de cada paso común y de cada pregunta (índice en la sección 6). |

## 3. Cómo reproducir el trabajo

```text
cd actividad-3
mysql -u root --default-character-set=utf8mb4 --table
mysql> SOURCE data_geografia.sql;     -- Paso 0: carga original (recrea la base geografia)
mysql> SOURCE actividad-3.sql;        -- o ejecutar el script bloque por bloque
```

En HeidiSQL o Workbench se carga `data_geografia.sql` como archivo SQL y luego se ejecuta `actividad-3.sql` bloque por bloque. Las comprobaciones están marcadas con `[ANTES]`, `[DESPUÉS]` y `[CONTROL]` dentro del script.

## 4. Orden de trabajo seguido

1. **Paso 0** · Importar `data_geografia.sql` y dejar una copia sin cambios de la carga original (`geografia_original`).
2. **Check-in (27 de noviembre)** · Pregunta 1, Pregunta 2 y Paso común **C1**.
3. **Preguntas 3 y 4** sobre la carga original (en la copia sin cambios).
4. **Pasos comunes C2 a C9.**
5. **Preguntas 5 y 6** (análisis después de la preparación común).
6. **Preguntas 7, 8 y 9** (mantenimiento; la 9 en una copia desechable).

## 5. Decisiones de diseño y criterios

**Atributos nuevos de la tabla `ciudad`** (la guía no fija los nombres):

| Paso | Atributo | Tipo y restricciones | Por qué |
|---|---|---|---|
| C1 | `poblacion_estimada` | `INT UNSIGNED NULL` + `CHECK (poblacion_estimada >= 0)` | Entero sin negativos; `NULL` = población desconocida. |
| C2 | `superficie_km2` | `DECIMAL(10,2) NULL` + `CHECK (superficie_km2 > 0)` | Exactamente dos decimales; si se conoce, mayor que cero; `NULL` = desconocida. |
| C3 | `activo` | `BOOLEAN NOT NULL DEFAULT TRUE` | Las ciudades existentes y las nuevas quedan activas (`1`). |
| C4 | `anio_referencia` | `YEAR NULL` | Un año de cuatro cifras; `NULL` si se desconoce. |
| C5 | `nombre` | `VARCHAR(200) NOT NULL` | Se amplía de 160 a 200 y se vuelve a declarar `NOT NULL` para no perder la restricción. |
| C6 | `departamento.observaciones` | `VARCHAR(250) NULL` | Atributo temporal: se crea, se comprueba y se elimina. |

**Criterios que aplican a todo el trabajo**

- **`NULL` es «desconocido», nunca `0`.** Por eso se usa `COUNT(columna)` para contar solo los datos conocidos, `IS NULL` para filtrar los desconocidos y `SUM`/`MAX`/`MIN`, que ignoran los `NULL`.
- **Palabra completa en «Isla» y «San».** En la Pregunta 1 y en la Pregunta 9 se interpreta que el enunciado habla de la *palabra* («Isla», «San») y no de cualquier texto que empiece o contenga esas letras. Para eso se compara contra el nombre rodeado de espacios (`CONCAT(' ', nombre, ' ') LIKE '% Isla %'`, o `'San %'` para el inicio). Cada una trae una consulta de comprobación que muestra qué coincidencias de la subcadena se descartaron y por qué.
- **Preguntas 3 y 4 sobre la carga original.** Antes de aplicar C1 se crea `geografia_original` con `CREATE TABLE … LIKE` + `INSERT … SELECT`. Es la «copia local sin cambios» que permite la guía, y evita recargar el script.
- **Datos ficticios.** «Zona de Pruebas», «Puerto Laboratorio» y «Villa Ensayo» (pasos C8 y C9) son ficticios. Como la Zona de Pruebas se registra como una división de Colombia, aparece en las Preguntas 5 y 6.

## 6. Índice de evidencias

Todas las capturas están en [`evidencias/`](./evidencias/) y muestran el resultado tal como lo devuelve MySQL.

| Paso o pregunta | Qué muestra | Archivo(s) |
|---|---|---|
| Paso 0 | Versión de MySQL, entorno Laragon y conteos iniciales | `BD CERO.JPG`, `Laragon1.JPG` |
| **Pregunta 1** | Países y territorios con la palabra «Isla» | `pregunta 1.1.JPG` |
| Pregunta 1 (comprobación) | Las 21 coincidencias de `%Isla%` clasificadas | `pregunta 1.2.JPG` |
| **Pregunta 2** | Ficha geográfica de Buenaventura | `pregunta 2.JPG` |
| **Paso C1** | `DESCRIBE` antes y después, restricción `CHECK` y estado de los datos | `C1 ANTES.JPG`, `C1 DESP CTRL.JPG`, `C1 CHECK.JPG`, `C1 CIUDAD.JPG` |
| **Pregunta 3** | Divisiones de Colombia sin ciudades (resultado vacío) | `pregunta 3.JPG` |
| Pregunta 3 (comprobación) | Por qué el resultado está vacío | `pregunta 3 comprobacion.JPG` |
| **Pregunta 4** | Países, divisiones y ciudades por continente | `pregunta 4.JPG` |
| Pregunta 4 (comprobación) | Conteo inflado sin `DISTINCT` | `pregunta 4 comprobacion.JPG` |
| **Paso C2** | Superficie: antes, después y restricción `CHECK` | `c2 antes.JPG`, `c2 desp ctrl.JPG`, `c2 check.JPG` |
| **Paso C3** | Activo: antes, después y estado de los registros | `c3 antes.JPG`, `c3 desp ctrl.JPG`, `c3.JPG` |
| **Paso C4** | Año de referencia: antes, después y conteo | `c4 antes.JPG`, `c4 desp ctrl.JPG`, `c4.JPG` |
| **Paso C5** | Longitud de `nombre`: antes, después e índice único | `c5 ant.JPG`, `c5 desp.JPG`, `c5.JPG` |
| **Paso C6** | Columna temporal creada, eliminada y datos intactos | `c6 ant.JPG`, `c6 comprobacion.JPG`, `c6 des ctrl.JPG`, `c6.JPG` |
| **Paso C7** | Las diez ciudades antes y después, y control | `c7 ant.JPG`, `c7 desp ctrl.JPG`, `c7.JPG` |
| **Paso C8** | Registro «Zona de Pruebas» antes y después | `c8 ant.JPG`, `c8 desp ctrl.JPG`, `c8.JPG` |
| **Paso C9** | Las dos ciudades ficticias y el conteo | `c9 ant.JPG`, `c9 desp.JPG`, `c9 ctrl.JPG` |
| **Pregunta 5** | Mayor y menor población por departamento | `pregunta 5.JPG` |
| **Pregunta 6** | Ciudades, población conocida y suma por departamento | `pregunta 6.JPG` |
| Pregunta 6 (apoyo) | Totales de Colombia y cobertura por país | `pregunta 6 analisis.JPG`, `pregunta 6 divisiones.JPG` |
| **Pregunta 7** | Antioquia antes y después de desactivar | `pregunta 7.JPG`, `pregunta 7 desp.JPG`, `pregunta 7 activo.JPG` |
| **Pregunta 8** | Antioquia antes y después de reactivar | `pregunta 8 ant.JPG`, `pregunta 8 desp.JPG`, `pregunta 8 ctrl.JPG` |
| **Pregunta 9** (1/3) | Copia creada, candidatas y respaldo | `pregunta 9.1.JPG`, `pregunta 9.2.JPG`, `pregunta 9.3.JPG` |
| **Pregunta 9** (2/3) | Registros afectados después del `DELETE` | `pregunta 9.4.JPG`, `pregunta 9.4 2.JPG`, `pregunta 9.4 3.JPG` |
| **Pregunta 9** (3/3) | Restauración, comparación con la original y limpieza | `pregunta 9.5.JPG`, `limpieza y retorno.JPG` |

---

## 7. Paso 0 · Carga original y copia sin cambios

![Paso 0 - Base en cero](evidencias/BD%20CERO.JPG)
![Paso 0 - Entorno Laragon](evidencias/Laragon1.JPG)

Se importa `data_geografia.sql`, que deja la base `geografia` con cuatro tablas: `continente`, `pais`, `departamento` (divisiones administrativas) y `ciudad`. Se comprueba la versión y el volumen de datos:

```sql
SELECT VERSION() AS version_mysql, DATABASE() AS base_en_uso;

SELECT (SELECT COUNT(*) FROM continente)   AS continentes,
       (SELECT COUNT(*) FROM pais)         AS paises_y_territorios,
       (SELECT COUNT(*) FROM departamento) AS divisiones_administrativas,
       (SELECT COUNT(*) FROM ciudad)       AS ciudades;
```

| continentes | paises_y_territorios | divisiones_administrativas | ciudades |
|---:|---:|---:|---:|
| 6 | 249 | 82 | 48 |

La copia `geografia_original` se crea **antes de C1** y devuelve los mismos cuatro conteos (6 · 249 · 82 · 48). Se usa solo para las preguntas 3 y 4 y para comprobar el paso C6.

---

## 8. Check-in y consultas sobre la carga original

### Pregunta 1 · Países y territorios con la palabra «Isla»

![Pregunta 1](evidencias/pregunta%201.1.JPG)

**Solución.** Se busca la palabra completa «Isla». Al rodear el nombre con espacios, el patrón `'% Isla %'` solo coincide con la palabra aislada y no con «Islas …» ni con «Islandia».

```sql
SELECT nombre AS pais_o_territorio,
       codigo_iso2,
       codigo_iso3
FROM pais
WHERE CONCAT(' ', nombre, ' ') LIKE '% Isla %'
ORDER BY nombre;
```

| pais_o_territorio | codigo_iso2 | codigo_iso3 |
|---|---|---|
| Isla Bouvet | BV | BVT |
| Isla de Man | IM | IMN |
| Isla de Navidad | CX | CXR |
| Isla Norfolk | NF | NFK |

**Comprobación.** Con el patrón ingenuo `LIKE '%Isla%'` se obtienen **21** nombres; esta consulta los clasifica:

![Pregunta 1, comprobación](evidencias/pregunta%201.2.JPG)

```sql
SELECT nombre AS pais_o_territorio,
       CASE
         WHEN CONCAT(' ', nombre, ' ') LIKE '% Isla %'  THEN 'Palabra Isla (cumple)'
         WHEN CONCAT(' ', nombre, ' ') LIKE '% Islas %' THEN 'Plural Islas (descartada)'
         ELSE 'Parte de otra palabra (descartada)'
       END AS clasificacion
FROM pais
WHERE nombre LIKE '%Isla%'
ORDER BY clasificacion, nombre;
```

**Interpretación.** De las 21 coincidencias de la cadena «Isla», **4** contienen la palabra «Isla», **16** son «Islas …» (plural) y **1** es «Islandia», que solo contiene esas letras dentro de otra palabra. Si el grupo prefiriera la lectura amplia, bastaría reemplazar el filtro por `nombre LIKE '%Isla%'`.

### Pregunta 2 · Ficha geográfica de Buenaventura

![Pregunta 2](evidencias/pregunta%202.JPG)

**Solución.** La jerarquía es ciudad → departamento → país → continente, así que se encadenan tres `JOIN` por las claves foráneas.

```sql
SELECT c.nombre          AS ciudad,
       c.codigo_divipola AS codigo_divipola,
       d.nombre          AS departamento,
       p.nombre          AS pais,
       co.nombre         AS continente
FROM ciudad c
JOIN departamento d ON d.id_departamento = c.id_departamento
JOIN pais p         ON p.id_pais         = d.id_pais
JOIN continente co  ON co.id_continente  = p.id_continente
WHERE c.nombre = 'Buenaventura';
```

| ciudad | codigo_divipola | departamento | pais | continente |
|---|---|---|---|---|
| Buenaventura | 76109 | Valle del Cauca | Colombia | América |

### Paso común C1 · Población estimada

![Paso C1 - Antes](evidencias/C1%20ANTES.JPG)
![Paso C1 - Después y control](evidencias/C1%20DESP%20CTRL.JPG)
![Paso C1 - Restricción CHECK](evidencias/C1%20CHECK.JPG)
![Paso C1 - Conteo ciudad](evidencias/C1%20CIUDAD.JPG)

**Solución.** `UNSIGNED` impide negativos y `NULL` permite el dato desconocido. Además se declara la restricción `CHECK` para que la regla «mayor o igual a cero» quede explícita y con nombre.

```sql
DESCRIBE ciudad;

ALTER TABLE ciudad
  ADD COLUMN poblacion_estimada INT UNSIGNED NULL
      COMMENT 'Población estimada en habitantes; NULL = desconocida',
  ADD CONSTRAINT chk_ciudad_poblacion CHECK (poblacion_estimada >= 0);

DESCRIBE ciudad;
```

**Comprobación.** Antes, `ciudad` tenía 4 atributos; después aparece `poblacion_estimada | int unsigned | YES | NULL`. La restricción quedó registrada y las 48 ciudades existentes quedan con población desconocida (0 con valor), no en cero:

```sql
SELECT CONSTRAINT_NAME, CHECK_CLAUSE
FROM information_schema.CHECK_CONSTRAINTS
WHERE CONSTRAINT_SCHEMA = DATABASE()
  AND CONSTRAINT_NAME = 'chk_ciudad_poblacion';

SELECT COUNT(*) AS ciudades, COUNT(poblacion_estimada) AS con_poblacion_conocida
FROM ciudad;
```

| CONSTRAINT_NAME | CHECK_CLAUSE |
|---|---|
| chk_ciudad_poblacion | (`poblacion_estimada` >= 0) |

| ciudades | con_poblacion_conocida |
|---:|---:|
| 48 | 0 |

---

## 9. Preguntas 3 y 4 · Sobre la carga original

Se ejecutan en `geografia_original` (copia sin cambios), como pide la guía.

```sql
USE geografia_original;
```

### Pregunta 3 · Divisiones de Colombia sin ciudades registradas

![Pregunta 3](evidencias/pregunta%203.JPG)

**Solución.** `LEFT JOIN` conserva todas las divisiones; las que no encuentran ciudad quedan con `c.id_ciudad` en `NULL`, y ese `NULL` es lo que se filtra (anti-join).

```sql
SELECT d.id_departamento,
       d.codigo_iso3166_2,
       d.nombre AS division_administrativa,
       d.tipo
FROM departamento d
JOIN pais p ON p.id_pais = d.id_pais
LEFT JOIN ciudad c ON c.id_departamento = d.id_departamento
WHERE p.codigo_iso2 = 'CO'
  AND c.id_ciudad IS NULL
ORDER BY d.nombre;
```

**Resultado: `Empty set` (0 filas).** No es un error de la consulta; lo respalda esta comprobación:

![Pregunta 3, comprobación](evidencias/pregunta%203%20comprobacion.JPG)

```sql
SELECT COUNT(*)  AS divisiones_colombia,
       SUM(x.n = 0) AS divisiones_sin_ciudades,
       MIN(x.n)  AS minimo_de_ciudades_por_division,
       MAX(x.n)  AS maximo_de_ciudades_por_division
FROM (SELECT d.id_departamento, COUNT(c.id_ciudad) AS n
      FROM departamento d
      JOIN pais p ON p.id_pais = d.id_pais
      LEFT JOIN ciudad c ON c.id_departamento = d.id_departamento
      WHERE p.codigo_iso2 = 'CO'
      GROUP BY d.id_departamento) x;
```

| divisiones_colombia | divisiones_sin_ciudades | minimo_de_ciudades_por_division | maximo_de_ciudades_por_division |
|---:|---:|---:|---:|
| 33 | 0 | 1 | 4 |

**Interpretación.** En la carga original las 33 divisiones de Colombia tienen entre 1 y 4 ciudades registradas, así que ninguna queda sin ciudades.

### Pregunta 4 · Países, divisiones y ciudades por continente

![Pregunta 4](evidencias/pregunta%204.JPG)

**Solución.** Al encadenar `JOIN`, cada país se repite por cada una de sus divisiones y cada división por cada una de sus ciudades. Por eso se cuenta con `COUNT(DISTINCT id)`. Los `LEFT JOIN` conservan los continentes y países que no tienen niveles inferiores.

```sql
SELECT co.nombre                        AS continente,
       COUNT(DISTINCT p.id_pais)        AS paises_y_territorios,
       COUNT(DISTINCT d.id_departamento) AS divisiones_administrativas,
       COUNT(DISTINCT c.id_ciudad)      AS ciudades
FROM continente co
LEFT JOIN pais p         ON p.id_continente   = co.id_continente
LEFT JOIN departamento d ON d.id_pais         = p.id_pais
LEFT JOIN ciudad c       ON c.id_departamento = d.id_departamento
GROUP BY co.id_continente, co.nombre
ORDER BY co.id_continente;
```

| continente | paises_y_territorios | divisiones_administrativas | ciudades |
|---|---:|---:|---:|
| África | 58 | 0 | 0 |
| América | 55 | 82 | 48 |
| Asia | 53 | 0 | 0 |
| Europa | 52 | 0 | 0 |
| Oceanía | 26 | 0 | 0 |
| Antártida | 5 | 0 | 0 |

**Interpretación.** Las columnas suman 249 países y territorios, 82 divisiones y 48 ciudades, que son exactamente los totales del Paso 0: no hay conteos duplicados. Solo América tiene divisiones y ciudades porque la carga incluye divisiones únicamente de Colombia, Perú y Ecuador, y ciudades solo de Colombia.

**Comprobación.** Sin `DISTINCT`, América aparecería con 149 países en lugar de 55, porque cada país se repite una vez por cada fila de sus divisiones y ciudades (48 filas de Colombia + 25 de Perú + 24 de Ecuador + 52 países sin divisiones = 149).

![Pregunta 4, comprobación](evidencias/pregunta%204%20comprobacion.JPG)

```sql
SELECT co.nombre                 AS continente,
       COUNT(p.id_pais)          AS paises_contados_sin_distinct,
       COUNT(DISTINCT p.id_pais) AS paises_reales
FROM continente co
LEFT JOIN pais p         ON p.id_continente   = co.id_continente
LEFT JOIN departamento d ON d.id_pais         = p.id_pais
LEFT JOIN ciudad c       ON c.id_departamento = d.id_departamento
GROUP BY co.id_continente, co.nombre
ORDER BY co.id_continente;
```

Al terminar se vuelve a la base de trabajo con `USE geografia;`.

---

## 10. Preparación común · Pasos C2 a C9

En cada paso se muestra el estado **antes**, el `ALTER`/`INSERT`/`UPDATE` y el estado **después**.

### Paso común C2 · Superficie en km²

![Paso C2 - Antes](evidencias/c2%20antes.JPG)
![Paso C2 - Después y control](evidencias/c2%20desp%20ctrl.JPG)
![Paso C2 - Restricción CHECK](evidencias/c2%20check.JPG)

`DECIMAL(10,2)` guarda exactamente dos decimales (hasta 99 999 999,99 km²). `NULL` permite la superficie desconocida; si hay valor, el `CHECK` exige que sea mayor que cero.

```sql
ALTER TABLE ciudad
  ADD COLUMN superficie_km2 DECIMAL(10,2) NULL
      COMMENT 'Superficie en km2 con dos decimales; NULL = desconocida',
  ADD CONSTRAINT chk_ciudad_superficie CHECK (superficie_km2 > 0);
```

**Comprobación.** `DESCRIBE ciudad` pasa de 5 a 6 atributos (`superficie_km2 | decimal(10,2) | YES | NULL`) y `CHECK_CONSTRAINTS` muestra `chk_ciudad_superficie → (`superficie_km2` > 0)`.

### Paso común C3 · Activo / inactivo

![Paso C3 - Antes](evidencias/c3%20antes.JPG)
![Paso C3 - Después y control](evidencias/c3%20desp%20ctrl.JPG)
![Paso C3 - Conteo](evidencias/c3.JPG)

`BOOLEAN` (sinónimo de `TINYINT(1)`) con `NOT NULL DEFAULT TRUE`. Al agregar una columna con valor por defecto, MySQL lo asigna también a las filas que ya existían, por lo que todas quedan activas; las filas nuevas toman el mismo valor si no se indica otro.

```sql
ALTER TABLE ciudad
  ADD COLUMN activo BOOLEAN NOT NULL DEFAULT TRUE
      COMMENT '1 = activo, 0 = inactivo';

SELECT activo, COUNT(*) AS ciudades
FROM ciudad
GROUP BY activo;
```

| activo | ciudades |
|---:|---:|
| 1 | 48 |

### Paso común C4 · Año de referencia

![Paso C4 - Antes](evidencias/c4%20antes.JPG)
![Paso C4 - Después y control](evidencias/c4%20desp%20ctrl.JPG)
![Paso C4 - Conteo](evidencias/c4.JPG)

`YEAR` guarda un año de cuatro cifras y admite `NULL` cuando se desconoce.

```sql
ALTER TABLE ciudad
  ADD COLUMN anio_referencia YEAR NULL
      COMMENT 'Año de referencia de las estimaciones; NULL = desconocido';
```

**Comprobación.** Aparece `anio_referencia | year | YES | NULL`; las 48 ciudades quedan con el año sin valor (`con_anio_de_referencia = 0`).

### Paso común C5 · Nombre de la ciudad a 200 caracteres

![Paso C5 - Antes](evidencias/c5%20ant.JPG)
![Paso C5 - Después](evidencias/c5%20desp.JPG)
![Paso C5 - Índice único](evidencias/c5.JPG)

`MODIFY COLUMN` redefine toda la columna, así que hay que volver a declarar `NOT NULL`; si no, la restricción se perdería. El juego de caracteres y la comparación (`utf8mb4_unicode_ci`) se heredan de la tabla y no cambian.

```sql
ALTER TABLE ciudad
  MODIFY COLUMN nombre VARCHAR(200) NOT NULL;
```

**Comprobación.** `information_schema` confirma el cambio y que se conservan las restricciones:

| | COLUMN_TYPE | longitud_maxima | IS_NULLABLE | COLLATION_NAME |
|---|---|---:|---|---|
| Antes | varchar(160) | 160 | NO | utf8mb4_unicode_ci |
| Después | varchar(200) | 200 | NO | utf8mb4_unicode_ci |

La clave única `uk_ciudad_depto_nombre (id_departamento, nombre)` sigue intacta y las 48 ciudades conservan su nombre (`nombres_no_nulos = 48`).

### Paso común C6 · Atributo temporal en departamento

![Paso C6 - Antes](evidencias/c6%20ant.JPG)
![Paso C6 - Comprobación de creación](evidencias/c6%20comprobacion.JPG)
![Paso C6 - Después de eliminar](evidencias/c6%20des%20ctrl.JPG)
![Paso C6 - Control de datos](evidencias/c6.JPG)

Se crea `observaciones`, se comprueba que existe y se elimina. Para demostrar que no se perdió ningún dato se compara `departamento` contra la copia sin cambios.

```sql
ALTER TABLE departamento
  ADD COLUMN observaciones VARCHAR(250) NULL
      COMMENT 'Atributo temporal (se elimina en este mismo paso)';

ALTER TABLE departamento
  DROP COLUMN observaciones;
```

| | Resultado |
|---|---|
| Después de crear | `DESCRIBE departamento` muestra `observaciones \| varchar(250) \| YES`; `information_schema` confirma longitud 250 |
| Después de eliminar | `DESCRIBE departamento` vuelve a mostrar los 6 atributos originales |
| Datos | `divisiones_despues = 82`, `divisiones_en_copia_original = 82`, `filas_perdidas_o_distintas = 0` |

### Paso común C7 · Diez ciudades con población y superficie

![Paso C7 - Antes](evidencias/c7%20ant.JPG)
![Paso C7 - Después y control](evidencias/c7%20desp%20ctrl.JPG)
![Paso C7 - Conteo](evidencias/c7.JPG)

Una sola sentencia `UPDATE` con `CASE` por código DIVIPOLA asigna población y superficie a cada ciudad. El `WHERE` limita el cambio exactamente a esos diez códigos, de modo que las demás ciudades no se modifican. Año de referencia: 2026.

<details>
<summary>Ver el UPDATE completo</summary>

```sql
UPDATE ciudad
SET poblacion_estimada = CASE codigo_divipola
        WHEN '05001' THEN 2500000
        WHEN '05088' THEN 550000
        WHEN '76001' THEN 2200000
        WHEN '76109' THEN 310000
        WHEN '76520' THEN 350000
        WHEN '76834' THEN 210000
        WHEN '27001' THEN 130000
        WHEN '19001' THEN 320000
        WHEN '52001' THEN 400000
        WHEN '52356' THEN 115000
    END,
    superficie_km2 = CASE codigo_divipola
        WHEN '05001' THEN 380.00
        WHEN '05088' THEN 150.00
        WHEN '76001' THEN 560.00
        WHEN '76109' THEN 6078.00
        WHEN '76520' THEN 1160.00
        WHEN '76834' THEN 910.00
        WHEN '27001' THEN 3300.00
        WHEN '19001' THEN 512.00
        WHEN '52001' THEN 1100.00
        WHEN '52356' THEN 1700.00
    END,
    anio_referencia = 2026
WHERE codigo_divipola IN ('05001','05088','76001','76109','76520','76834','27001','19001','52001','52356');
```

</details>

**Antes.** Las diez ciudades tienen `NULL` en población, superficie y año. **Después:**

| codigo_divipola | nombre | poblacion_estimada | superficie_km2 | anio_referencia |
|---|---|---:|---:|---:|
| 05001 | Medellín | 2500000 | 380.00 | 2026 |
| 05088 | Bello | 550000 | 150.00 | 2026 |
| 19001 | Popayán | 320000 | 512.00 | 2026 |
| 27001 | Quibdó | 130000 | 3300.00 | 2026 |
| 52001 | Pasto | 400000 | 1100.00 | 2026 |
| 52356 | Ipiales | 115000 | 1700.00 | 2026 |
| 76001 | Cali | 2200000 | 560.00 | 2026 |
| 76109 | Buenaventura | 310000 | 6078.00 | 2026 |
| 76520 | Palmira | 350000 | 1160.00 | 2026 |
| 76834 | Tuluá | 210000 | 910.00 | 2026 |

**Control.** De 48 ciudades solo 10 tienen población, superficie y año (`con_poblacion = con_superficie = con_anio_de_referencia = 10`); las otras 38 siguen sin datos.

### Paso común C8 · «Zona de Pruebas»

![Paso C8 - Antes](evidencias/c8%20ant.JPG)
![Paso C8 - Después y control](evidencias/c8%20desp%20ctrl.JPG)
![Paso C8 - Conteo](evidencias/c8.JPG)

El país se obtiene con una subconsulta (`codigo_iso2 = 'CO'`) para no escribir su identificador a mano. El código local queda en `NULL`.

```sql
INSERT INTO departamento (id_pais, codigo_iso3166_2, codigo_local, nombre, tipo)
VALUES ((SELECT id_pais FROM pais WHERE codigo_iso2 = 'CO'),
        'CO-ZPR', NULL, 'Zona de Pruebas', 'Zona experimental');
```

| id_departamento | codigo_iso3166_2 | codigo_local | nombre | tipo | pais |
|---:|---|---|---|---|---|
| 83 | CO-ZPR | NULL | Zona de Pruebas | Zona experimental | Colombia |

Las divisiones de Colombia pasan de 33 a 34.

### Paso común C9 · Puerto Laboratorio y Villa Ensayo

![Paso C9 - Antes](evidencias/c9%20ant.JPG)
![Paso C9 - Después](evidencias/c9%20desp.JPG)
![Paso C9 - Control](evidencias/c9%20ctrl.JPG)

Las dos ciudades se asocian a la Zona de Pruebas por su código `CO-ZPR`. `codigo_divipola` queda en `NULL` y `activo` no se indica: toma el valor por defecto definido en C3.

```sql
INSERT INTO ciudad (id_departamento, codigo_divipola, nombre,
                    poblacion_estimada, superficie_km2, anio_referencia)
VALUES ((SELECT id_departamento FROM departamento WHERE codigo_iso3166_2 = 'CO-ZPR'),
        NULL, 'Puerto Laboratorio', 12000, 40.00, 2026),
       ((SELECT id_departamento FROM departamento WHERE codigo_iso3166_2 = 'CO-ZPR'),
        NULL, 'Villa Ensayo', 8000, 25.00, 2026);
```

| id_ciudad | ciudad | codigo_divipola | division | poblacion_estimada | superficie_km2 | anio_referencia | activo |
|---:|---|---|---|---:|---:|---:|---:|
| 49 | Puerto Laboratorio | NULL | Zona de Pruebas | 12000 | 40.00 | 2026 | 1 |
| 50 | Villa Ensayo | NULL | Zona de Pruebas | 8000 | 25.00 | 2026 | 1 |

Las ciudades pasan de 48 a 50.

---

## 11. Consultas de análisis después de la preparación común

### Pregunta 5 · Mayor y menor población conocida por departamento

![Pregunta 5](evidencias/pregunta%205.JPG)

**Solución.** Se descartan las ciudades con población `NULL` (un dato desconocido no es un mínimo de cero) y se agrupa por departamento. Los departamentos sin ninguna estimación no aparecen, tal como pide el enunciado («con estimaciones disponibles»).

```sql
SELECT d.nombre                    AS departamento,
       COUNT(c.poblacion_estimada) AS ciudades_con_poblacion,
       MAX(c.poblacion_estimada)   AS mayor_poblacion,
       MIN(c.poblacion_estimada)   AS menor_poblacion
FROM departamento d
JOIN ciudad c ON c.id_departamento = d.id_departamento
WHERE c.poblacion_estimada IS NOT NULL
GROUP BY d.id_departamento, d.nombre
ORDER BY d.nombre;
```

| departamento | ciudades_con_poblacion | mayor_poblacion | menor_poblacion |
|---|---:|---:|---:|
| Antioquia | 2 | 2500000 | 550000 |
| Cauca | 1 | 320000 | 320000 |
| Chocó | 1 | 130000 | 130000 |
| Nariño | 2 | 400000 | 115000 |
| Valle del Cauca | 4 | 2200000 | 210000 |
| Zona de Pruebas | 2 | 12000 | 8000 |

**Interpretación.** Solo 6 de las 34 divisiones de Colombia tienen estimaciones. En Cauca y Chocó hay una única ciudad con dato, por eso su mayor y su menor población coinciden. La Zona de Pruebas aparece porque el paso C8 la registró como división de Colombia (es un dato ficticio).

### Pregunta 6 · Ciudades, población conocida y suma por departamento

![Pregunta 6](evidencias/pregunta%206.JPG)

**Solución.** `LEFT JOIN` conserva todas las divisiones de Colombia. `COUNT(c.id_ciudad)` cuenta las ciudades registradas y `COUNT(c.poblacion_estimada)` solo las que tienen población conocida (ignora los `NULL`). `SUM` devuelve `NULL` y no `0` cuando ninguna ciudad tiene dato, así se distingue «población desconocida» de «población cero».

```sql
SELECT d.nombre                    AS departamento,
       d.tipo,
       COUNT(c.id_ciudad)          AS ciudades_registradas,
       COUNT(c.poblacion_estimada) AS ciudades_con_poblacion,
       SUM(c.poblacion_estimada)   AS poblacion_conocida
FROM departamento d
JOIN pais p ON p.id_pais = d.id_pais
LEFT JOIN ciudad c ON c.id_departamento = d.id_departamento
WHERE p.codigo_iso2 = 'CO'
GROUP BY d.id_departamento, d.nombre, d.tipo
ORDER BY d.nombre;
```

El resultado tiene 34 filas (una por división de Colombia). Las seis con población conocida son:

| departamento | tipo | ciudades_registradas | ciudades_con_poblacion | poblacion_conocida |
|---|---|---:|---:|---:|
| Antioquia | Departamento | 4 | 2 | 3050000 |
| Cauca | Departamento | 1 | 1 | 320000 |
| Chocó | Departamento | 1 | 1 | 130000 |
| Nariño | Departamento | 2 | 2 | 515000 |
| Valle del Cauca | Departamento | 4 | 4 | 3070000 |
| Zona de Pruebas | Zona experimental | 2 | 2 | 20000 |

Las otras 28 divisiones tienen 1 a 3 ciudades registradas, `ciudades_con_poblacion = 0` y `poblacion_conocida = NULL` (no 0).

**Apoyo para la explicación.** Estas dos consultas completan el análisis:

![Pregunta 6, apoyo totales](evidencias/pregunta%206%20analisis.JPG)
![Pregunta 6, apoyo divisiones](evidencias/pregunta%206%20divisiones.JPG)

```sql
SELECT COUNT(*)                  AS ciudades_registradas,
       COUNT(poblacion_estimada) AS ciudades_con_poblacion,
       SUM(poblacion_estimada)   AS suma_poblacion_conocida
FROM ciudad;

SELECT p.nombre                                  AS pais,
       COUNT(DISTINCT d.id_departamento)         AS divisiones_registradas,
       COUNT(DISTINCT CASE WHEN c.id_ciudad IS NULL
                           THEN d.id_departamento END) AS divisiones_sin_ciudades,
       COUNT(c.id_ciudad)                        AS ciudades_registradas
FROM pais p
JOIN departamento d ON d.id_pais = p.id_pais
LEFT JOIN ciudad c  ON c.id_departamento = d.id_departamento
GROUP BY p.id_pais, p.nombre
ORDER BY p.nombre;
```

| ciudades_registradas | ciudades_con_poblacion | suma_poblacion_conocida |
|---:|---:|---:|
| 50 | 12 | 7105000 |

| pais | divisiones_registradas | divisiones_sin_ciudades | ciudades_registradas |
|---|---:|---:|---:|
| Colombia | 34 | 0 | 50 |
| Ecuador | 24 | 24 | 0 |
| Perú | 25 | 25 | 0 |

**¿Por qué la suma no representa la población real de Colombia?**

1. **Solo suma 12 de las 50 ciudades registradas.** Las otras 38 tienen la población en `NULL` (desconocida, no cero), y `SUM` las ignora. Los 7 105 000 habitantes son únicamente la población de las ciudades que tienen dato.
2. **La carga es una muestra.** `data_geografia.sql` dice que solo incluye «ciudades principales de ejemplo» y que la carga completa tiene 1 122 municipios; aquí hay 48 ciudades reales. Faltan casi todos los municipios del país.
3. **Incluye datos ficticios.** Los 20 000 habitantes de la Zona de Pruebas (paso C9) no corresponden a ningún lugar real.
4. **Las cifras son estimaciones puntuales** (año de referencia 2026) y no un censo, y la población de un departamento no es solo la de sus ciudades principales. Colombia tiene del orden de 50 millones de habitantes, muy por encima de 7,1 millones.

**¿Por qué la ausencia de registros no demuestra que un departamento carezca de ciudades?**

1. **Perú y Ecuador** tienen sus 25 y 24 divisiones sin una sola ciudad registrada (`divisiones_sin_ciudades = divisiones_registradas`), y es evidente que tienen ciudades: la base solo carga ciudades de Colombia. Cero registros significa «no se cargaron», no «no existen».
2. **Los departamentos de Colombia** tienen entre 1 y 4 ciudades registradas; Antioquia aparece con 4 aunque tiene más de cien municipios. El número de filas mide cuánta información se capturó, no cuántas ciudades hay en la realidad.
3. En general, **un `NULL` o un conteo en cero describe lo que la base sabe**, no lo que existe. Por eso las consultas distinguen siempre «desconocido» de «cero real».

---

## 12. Operaciones de mantenimiento

### Pregunta 7 · Desactivar las ciudades de Antioquia con población desconocida

![Pregunta 7 - Antes](evidencias/pregunta%207.JPG)
![Pregunta 7 - Después](evidencias/pregunta%207%20desp.JPG)
![Pregunta 7 - Control activo](evidencias/pregunta%207%20activo.JPG)

**Solución.** Antioquia se identifica con su código `CO-ANT` (una subconsulta devuelve su `id_departamento`) y se filtran las ciudades con `poblacion_estimada IS NULL`. Se comprueba el estado antes y después.

```sql
UPDATE ciudad
SET activo = FALSE
WHERE id_departamento = (SELECT id_departamento FROM departamento
                         WHERE codigo_iso3166_2 = 'CO-ANT')
  AND poblacion_estimada IS NULL;
```

| ciudad | poblacion_estimada | activo antes | activo después |
|---|---:|---:|---:|
| Apartadó | NULL | 1 | **0** |
| Bello | 550000 | 1 | 1 |
| Envigado | NULL | 1 | **0** |
| Medellín | 2500000 | 1 | 1 |

**Control.** En toda la tabla quedan 48 ciudades activas y 2 inactivas (`Apartadó` y `Envigado`): ninguna otra ciudad cambió.

### Pregunta 8 · Reactivar las ciudades desactivadas

![Pregunta 8 - Antes](evidencias/pregunta%208%20ant.JPG)
![Pregunta 8 - Después](evidencias/pregunta%208%20desp.JPG)
![Pregunta 8 - Control](evidencias/pregunta%208%20ctrl.JPG)

**Solución.** Se reactivan exactamente las ciudades de Antioquia que están inactivas y con población desconocida, es decir, las que dejó la pregunta 7 (antes de ella todas estaban activas por el paso C3).

```sql
UPDATE ciudad
SET activo = TRUE
WHERE id_departamento = (SELECT id_departamento FROM departamento
                         WHERE codigo_iso3166_2 = 'CO-ANT')
  AND activo = FALSE
  AND poblacion_estimada IS NULL;
```

**Resultado.** Apartadó y Envigado vuelven a `activo = 1`. Control: las 50 ciudades están activas (`activo = 1 → 50`).

### Pregunta 9 · Retirar y restaurar ciudades «San» en una copia desechable

Todo ocurre en la base `geografia_copia`; la base `geografia` no se modifica.

**Paso 9.1 · Crear la copia desechable.** Se copian estructura, claves foráneas y datos de las cuatro tablas (el estado actual, ya con C1 a C9).

![Pregunta 9.1 - Copia](evidencias/pregunta%209.1.JPG)

<details>
<summary>Ver la creación de la copia</summary>

```sql
DROP DATABASE IF EXISTS geografia_copia;
CREATE DATABASE geografia_copia CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

CREATE TABLE geografia_copia.continente   LIKE geografia.continente;
CREATE TABLE geografia_copia.pais         LIKE geografia.pais;
CREATE TABLE geografia_copia.departamento LIKE geografia.departamento;
CREATE TABLE geografia_copia.ciudad       LIKE geografia.ciudad;

ALTER TABLE geografia_copia.pais
  ADD CONSTRAINT fk_pais_continente FOREIGN KEY (id_continente)
      REFERENCES geografia_copia.continente (id_continente);
ALTER TABLE geografia_copia.departamento
  ADD CONSTRAINT fk_depto_pais FOREIGN KEY (id_pais)
      REFERENCES geografia_copia.pais (id_pais);
ALTER TABLE geografia_copia.ciudad
  ADD CONSTRAINT fk_ciudad_departamento FOREIGN KEY (id_departamento)
      REFERENCES geografia_copia.departamento (id_departamento);

INSERT INTO geografia_copia.continente   SELECT * FROM geografia.continente;
INSERT INTO geografia_copia.pais         SELECT * FROM geografia.pais;
INSERT INTO geografia_copia.departamento SELECT * FROM geografia.departamento;
INSERT INTO geografia_copia.ciudad       SELECT * FROM geografia.ciudad;
```

</details>

**Paso 9.2 · Registros candidatos.** La condición es: ciudad de Colombia, nombre que comienza por «San» y población `NULL`. La consulta muestra también por qué «Santa Marta» **no** se retira: empieza por las letras «San», pero no es la palabra «San».

![Pregunta 9.2 - Candidatas](evidencias/pregunta%209.2.JPG)

```sql
USE geografia_copia;

SELECT c.id_ciudad, c.codigo_divipola, c.nombre AS ciudad, d.nombre AS departamento,
       c.poblacion_estimada,
       CASE WHEN c.nombre LIKE 'San %' THEN 'Palabra San (se retira)'
            ELSE 'Prefijo de otra palabra (se conserva)' END AS clasificacion
FROM ciudad c
JOIN departamento d ON d.id_departamento = c.id_departamento
JOIN pais p         ON p.id_pais         = d.id_pais
WHERE p.codigo_iso2 = 'CO'
  AND c.nombre LIKE 'San%'
  AND c.poblacion_estimada IS NULL
ORDER BY c.nombre;
```

| id_ciudad | codigo_divipola | ciudad | departamento | poblacion_estimada | clasificacion |
|---:|---|---|---|---|---|
| 43 | 88001 | San Andrés | Archipiélago de San Andrés, Providencia y Santa Catalina | NULL | Palabra San (se retira) |
| 46 | 95001 | San José del Guaviare | Guaviare | NULL | Palabra San (se retira) |
| 23 | 47001 | Santa Marta | Magdalena | NULL | Prefijo de otra palabra (se conserva) |

**Paso 9.3 · Respaldo de los registros afectados.** Antes de borrar se guardan los registros completos en `respaldo_ciudades_san`. Esa tabla documenta los registros afectados y permite restaurarlos.

![Pregunta 9.3 - Respaldo](evidencias/pregunta%209.3.JPG)

```sql
CREATE TABLE respaldo_ciudades_san AS
SELECT c.*
FROM ciudad c
JOIN departamento d ON d.id_departamento = c.id_departamento
JOIN pais p         ON p.id_pais         = d.id_pais
WHERE p.codigo_iso2 = 'CO'
  AND c.nombre LIKE 'San %'
  AND c.poblacion_estimada IS NULL;
```

| id_ciudad | id_departamento | codigo_divipola | nombre | poblacion_estimada | superficie_km2 | activo | anio_referencia |
|---:|---:|---|---|---|---|---:|---|
| 43 | 28 | 88001 | San Andrés | NULL | NULL | 1 | NULL |
| 46 | 17 | 95001 | San José del Guaviare | NULL | NULL | 1 | NULL |

**Paso 9.4 · Retirar las ciudades.** El `DELETE` usa la clave primaria listada en el respaldo, de modo que borra exactamente esos dos registros.

![Pregunta 9.4 - Conteo copia](evidencias/pregunta%209.4.JPG)
![Pregunta 9.4 - Verificación retiradas](evidencias/pregunta%209.4%202.JPG)
![Pregunta 9.4 - Restantes San](evidencias/pregunta%209.4%203.JPG)

```sql
DELETE FROM ciudad
WHERE id_ciudad IN (SELECT id_ciudad FROM respaldo_ciudades_san);
```

**Registros afectados: 2.** La copia pasa de 50 a **48** ciudades, las ciudades retiradas ya no existen (`retiradas_que_siguen_existiendo = 0`) y entre las que comienzan por «San» solo queda Santa Marta.

**Paso 9.5 · Restaurar la copia.** Se reinsertan los registros desde el respaldo con los mismos valores, incluida la clave primaria, y se compara la copia contra la base original `geografia`.

![Pregunta 9.5 - Restauración](evidencias/pregunta%209.5.JPG)

```sql
INSERT INTO ciudad (id_ciudad, id_departamento, codigo_divipola, nombre,
                    poblacion_estimada, superficie_km2, activo, anio_referencia)
SELECT id_ciudad, id_departamento, codigo_divipola, nombre,
       poblacion_estimada, superficie_km2, activo, anio_referencia
FROM respaldo_ciudades_san;
```

| ciudades_geografia | ciudades_copia | filas_diferentes |
|---:|---:|---:|
| 50 | 50 | 0 |

**Resultado.** La copia vuelve a tener 50 ciudades y 0 filas diferentes frente a `geografia` (se compara cada atributo, tratando los `NULL` como iguales entre sí con `<=>`). Las tres ciudades «San…» están de nuevo. Al final, `geografia` sigue con sus 50 ciudades: nunca fue modificada.

**Limpieza.** Terminadas las evidencias, el script elimina las copias auxiliares (`geografia_copia` y `geografia_original`) con `DROP DATABASE`. La base de trabajo `geografia` se conserva.

![Limpieza final](evidencias/limpieza%20y%20retorno.JPG)

---

## 13. Resumen de pasos y preguntas

| Bloque | Pasos y preguntas | Estado |
|---|---|---|
| Check-in | Preguntas 1 y 2, Paso C1 | Resueltos |
| Carga original | Preguntas 3 y 4 | Resueltas |
| Preparación común | Pasos C2 a C9 | Resueltos |
| Análisis | Preguntas 5 y 6 | Resueltas |
| Mantenimiento | Preguntas 7, 8 y 9 | Resueltas |