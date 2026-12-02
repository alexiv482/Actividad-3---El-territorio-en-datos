-- ============================================================================
-- ACTIVIDAD 3 · EL TERRITORIO EN DATOS
-- Grupo 04:  Estupiñan Valenzuela Erika Alexandra, Vivas Moreno Luygy Ruben,
-- Micolta Garces Jorge Ivan
-- Motor: MySQL 8.4.3 (utf8mb4)
-- ============================================================================

-- ============================================================================
-- PASO 0: CREAR COPIA DE RESPALDO DE LA CARGA ORIGINAL
-- (Se crea antes de C1 para evaluar las Preguntas 3 y 4 sin recargar)
-- ============================================================================
USE geografia;

DROP DATABASE IF EXISTS geografia_original;
CREATE DATABASE geografia_original CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

CREATE TABLE geografia_original.continente   LIKE geografia.continente;
CREATE TABLE geografia_original.pais         LIKE geografia.pais;
CREATE TABLE geografia_original.departamento LIKE geografia.departamento;
CREATE TABLE geografia_original.ciudad       LIKE geografia.ciudad;

ALTER TABLE geografia_original.pais
  ADD CONSTRAINT fk_orig_pais_continente FOREIGN KEY (id_continente)
      REFERENCES geografia_original.continente (id_continente);
ALTER TABLE geografia_original.departamento
  ADD CONSTRAINT fk_orig_depto_pais FOREIGN KEY (id_pais)
      REFERENCES geografia_original.pais (id_pais);
ALTER TABLE geografia_original.ciudad
  ADD CONSTRAINT fk_orig_ciudad_departamento FOREIGN KEY (id_departamento)
      REFERENCES geografia_original.departamento (id_departamento);

INSERT INTO geografia_original.continente   SELECT * FROM geografia.continente;
INSERT INTO geografia_original.pais         SELECT * FROM geografia.pais;
INSERT INTO geografia_original.departamento SELECT * FROM geografia.departamento;
INSERT INTO geografia_original.ciudad       SELECT * FROM geografia.ciudad;

-- [CONTROL] Verificación de carga original y copia
SELECT VERSION() AS version_mysql, DATABASE() AS base_en_uso;

SELECT (SELECT COUNT(*) FROM continente)   AS continentes,
       (SELECT COUNT(*) FROM pais)         AS paises_y_territorios,
       (SELECT COUNT(*) FROM departamento) AS divisiones_administrativas,
       (SELECT COUNT(*) FROM ciudad)       AS ciudades;


-- ============================================================================
-- BLOQUE 1: CHECK-IN (Preguntas 1 y 2 sobre carga original + Paso común C1)
-- ============================================================================
USE geografia;

-- Pregunta 1: Países y territorios que contienen la palabra «Isla» en su nombre
SELECT nombre AS pais_o_territorio,
        codigo_iso2,
        codigo_iso3
FROM pais
WHERE CONCAT(' ', nombre, ' ') LIKE '% Isla %'
ORDER BY nombre;

-- Pregunta 1 (comprobación): Clasificación de las 21 coincidencias de '%Isla%'
SELECT nombre AS pais_o_territorio,
        CASE
        WHEN CONCAT(' ', nombre, ' ') LIKE '% Isla %'  THEN 'Palabra Isla (cumple)'
        WHEN CONCAT(' ', nombre, ' ') LIKE '% Islas %' THEN 'Plural Islas (descartada)'
        ELSE 'Parte de otra palabra (descartada)'
        END AS clasificacion
FROM pais
WHERE nombre LIKE '%Isla%'
ORDER BY clasificacion, nombre;


-- Pregunta 2: Ficha geográfica de Buenaventura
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

-- Paso común C1: Agregar atributo población estimada (>= 0, permite NULL)
-- [ANTES]
DESCRIBE ciudad;

ALTER TABLE ciudad
ADD COLUMN poblacion_estimada INT UNSIGNED NULL
        COMMENT 'Población estimada en habitantes; NULL = desconocida',
ADD CONSTRAINT chk_ciudad_poblacion CHECK (poblacion_estimada >= 0);

-- [DESPUÉS y CONTROL]
DESCRIBE ciudad;

SELECT CONSTRAINT_NAME, CHECK_CLAUSE
FROM information_schema.CHECK_CONSTRAINTS
WHERE CONSTRAINT_SCHEMA = DATABASE()
AND CONSTRAINT_NAME = 'chk_ciudad_poblacion';

SELECT COUNT(*) AS ciudades, COUNT(poblacion_estimada) AS con_poblacion_conocida
FROM ciudad;

-- ============================================================================
-- BLOQUE 2: CONSULTAS RESTANTES SOBRE LA CARGA ORIGINAL (Preguntas 3 y 4)
-- ============================================================================
USE geografia_original;

-- Pregunta 3: Divisiones administrativas de Colombia sin ciudades registradas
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

-- Pregunta 3 (comprobación)
SELECT  COUNT(*)     AS divisiones_colombia,
        SUM(x.n = 0) AS divisiones_sin_ciudades,
        MIN(x.n)     AS minimo_de_ciudades_por_division,
        MAX(x.n)     AS maximo_de_ciudades_por_division
FROM (SELECT d.id_departamento, COUNT(c.id_ciudad) AS n
        FROM departamento d
        JOIN pais p ON p.id_pais = d.id_pais
        LEFT JOIN ciudad c ON c.id_departamento = d.id_departamento
        WHERE p.codigo_iso2 = 'CO'
        GROUP BY d.id_departamento) x;


-- Pregunta 4: Países, divisiones administrativas y ciudades por continente
SELECT co.nombre                         AS continente,
        COUNT(DISTINCT p.id_pais)         AS paises_y_territorios,
        COUNT(DISTINCT d.id_departamento) AS divisiones_administrativas,
        COUNT(DISTINCT c.id_ciudad)       AS ciudades
FROM continente co
LEFT JOIN pais p         ON p.id_continente   = co.id_continente
LEFT JOIN departamento d ON d.id_pais         = p.id_pais
LEFT JOIN ciudad c       ON c.id_departamento = d.id_departamento
GROUP BY co.id_continente, co.nombre
ORDER BY co.id_continente;

-- Pregunta 4 (comprobación sin DISTINCT)
SELECT co.nombre                 AS continente,
        COUNT(p.id_pais)          AS paises_contados_sin_distinct,
        COUNT(DISTINCT p.id_pais) AS paises_reales
FROM continente co
LEFT JOIN pais p         ON p.id_continente   = co.id_continente
LEFT JOIN departamento d ON d.id_pais         = p.id_pais
LEFT JOIN ciudad c       ON c.id_departamento = d.id_departamento
GROUP BY co.id_continente, co.nombre
ORDER BY co.id_continente;


-- ============================================================================
-- BLOQUE 3: PREPARACIÓN COMÚN RESTANTE (Pasos C2 a C9)
-- ============================================================================
USE geografia;

-- Paso común C2: Superficie en km² con dos decimales (> 0, permite NULL)
-- [ANTES]
DESCRIBE ciudad;

ALTER TABLE ciudad
ADD COLUMN superficie_km2 DECIMAL(10,2) NULL
        COMMENT 'Superficie en km2 con dos decimales; NULL = desconocida',
ADD CONSTRAINT chk_ciudad_superficie CHECK (superficie_km2 > 0);

-- [DESPUÉS y CONTROL]
DESCRIBE ciudad;

SELECT CONSTRAINT_NAME, CHECK_CLAUSE
FROM information_schema.CHECK_CONSTRAINTS
WHERE CONSTRAINT_SCHEMA = DATABASE()
AND CONSTRAINT_NAME = 'chk_ciudad_superficie';


-- Paso común C3: Atributo activo / inactivo (activos por defecto)
-- [ANTES]
DESCRIBE ciudad;

ALTER TABLE ciudad
ADD COLUMN activo BOOLEAN NOT NULL DEFAULT TRUE
        COMMENT '1 = activo, 0 = inactivo';

-- [DESPUÉS y CONTROL]
DESCRIBE ciudad;

SELECT activo, COUNT(*) AS ciudades
FROM ciudad
GROUP BY activo;

-- Paso común C4: Año de referencia de las estimaciones (permite NULL)
-- [ANTES]
DESCRIBE ciudad;

ALTER TABLE ciudad
ADD COLUMN anio_referencia YEAR NULL
        COMMENT 'Año de referencia de las estimaciones; NULL = desconocido';

-- [DESPUÉS y CONTROL]
DESCRIBE ciudad;

SELECT COUNT(*) AS ciudades, COUNT(anio_referencia) AS con_anio_de_referencia
FROM ciudad;


-- Paso común C5: Ampliar nombre de ciudad a 200 caracteres conservando restricciones
-- [ANTES]
SELECT COLUMN_TYPE, CHARACTER_MAXIMUM_LENGTH AS longitud_maxima, IS_NULLABLE, COLLATION_NAME
FROM information_schema.COLUMNS
WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ciudad' AND COLUMN_NAME = 'nombre';

ALTER TABLE ciudad
MODIFY COLUMN nombre VARCHAR(200) NOT NULL;

-- [DESPUÉS y CONTROL]
SELECT COLUMN_TYPE, CHARACTER_MAXIMUM_LENGTH AS longitud_maxima, IS_NULLABLE, COLLATION_NAME
FROM information_schema.COLUMNS
WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ciudad' AND COLUMN_NAME = 'nombre';

SHOW INDEX FROM ciudad WHERE Key_name = 'uk_ciudad_depto_nombre';


-- Paso común C6: Atributo temporal observaciones en departamento
-- [ANTES]
DESCRIBE departamento;

ALTER TABLE departamento
ADD COLUMN observaciones VARCHAR(250) NULL
        COMMENT 'Atributo temporal (se elimina en este mismo paso)';

-- [COMPROBACIÓN DE CREACIÓN]
DESCRIBE departamento;

ALTER TABLE departamento
DROP COLUMN observaciones;

-- [DESPUÉS DE ELIMINAR y CONTROL DE DATOS]
DESCRIBE departamento;

SELECT  (SELECT COUNT(*) FROM geografia.departamento)          AS divisiones_despues,
        (SELECT COUNT(*) FROM geografia_original.departamento) AS divisiones_en_copia_original,
        (SELECT COUNT(*)
        FROM geografia_original.departamento o
        LEFT JOIN geografia.departamento d
        ON o.id_departamento = d.id_departamento
        AND o.id_pais = d.id_pais
        AND o.codigo_iso3166_2 = d.codigo_iso3166_2
        AND o.codigo_local <=> d.codigo_local
        AND o.nombre = d.nombre
        AND o.tipo = d.tipo
        WHERE d.id_departamento IS NULL) AS filas_perdidas_o_distintas;


-- Paso común C7: Actualizar las 10 ciudades de práctica (año 2026)
-- [ANTES]
SELECT codigo_divipola, nombre, poblacion_estimada, superficie_km2, anio_referencia
FROM ciudad
WHERE codigo_divipola IN ('05001','05088','76001','76109','76520','76834','27001','19001','52001','52356')
ORDER BY codigo_divipola;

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

-- [DESPUÉS y CONTROL]
SELECT codigo_divipola, nombre, poblacion_estimada, superficie_km2, anio_referencia
FROM ciudad
WHERE codigo_divipola IN ('05001','05088','76001','76109','76520','76834','27001','19001','52001','52356')
ORDER BY codigo_divipola;

SELECT  COUNT(*)                  AS total_ciudades,
        COUNT(poblacion_estimada) AS con_poblacion,
        COUNT(superficie_km2)     AS con_superficie,
        COUNT(anio_referencia)    AS con_anio_de_referencia
FROM ciudad;


-- Paso común C8: Agregar registro ficticio «Zona de Pruebas» en Colombia
-- [ANTES]
SELECT COUNT(*) AS divisiones_colombia_antes
FROM departamento d
JOIN pais p ON p.id_pais = d.id_pais
WHERE p.codigo_iso2 = 'CO';

INSERT INTO departamento (id_pais, codigo_iso3166_2, codigo_local, nombre, tipo)
VALUES ((SELECT id_pais FROM pais WHERE codigo_iso2 = 'CO'),
        'CO-ZPR', NULL, 'Zona de Pruebas', 'Zona experimental');

-- [DESPUÉS y CONTROL]
SELECT d.id_departamento, d.codigo_iso3166_2, d.codigo_local, d.nombre, d.tipo, p.nombre AS pais
FROM departamento d
JOIN pais p ON p.id_pais = d.id_pais
WHERE d.codigo_iso3166_2 = 'CO-ZPR';

SELECT COUNT(*) AS divisiones_colombia_despues
FROM departamento d
JOIN pais p ON p.id_pais = d.id_pais
WHERE p.codigo_iso2 = 'CO';


-- Paso común C9: Agregar Puerto Laboratorio y Villa Ensayo a Zona de Pruebas
-- [ANTES]
SELECT COUNT(*) AS ciudades_antes FROM ciudad;

INSERT INTO ciudad (id_departamento, codigo_divipola, nombre,
                poblacion_estimada, superficie_km2, anio_referencia)
VALUES ((SELECT id_departamento FROM departamento WHERE codigo_iso3166_2 = 'CO-ZPR'),
        NULL, 'Puerto Laboratorio', 12000, 40.00, 2026),
        ((SELECT id_departamento FROM departamento WHERE codigo_iso3166_2 = 'CO-ZPR'),
        NULL, 'Villa Ensayo', 8000, 25.00, 2026);

-- [DESPUÉS y CONTROL]
SELECT c.id_ciudad, c.nombre AS ciudad, c.codigo_divipola, d.nombre AS division,
        c.poblacion_estimada, c.superficie_km2, c.anio_referencia, c.activo
FROM ciudad c
JOIN departamento d ON d.id_departamento = c.id_departamento
WHERE d.codigo_iso3166_2 = 'CO-ZPR';

SELECT COUNT(*) AS ciudades_despues FROM ciudad;

-- ============================================================================
-- BLOQUE 4: CONSULTAS DE ANÁLISIS (Preguntas 5 y 6)
-- ============================================================================

-- Pregunta 5: Mayor y menor población conocida por departamento con estimaciones
SELECT d.nombre                    AS departamento,
        COUNT(c.poblacion_estimada) AS ciudades_con_poblacion,
        MAX(c.poblacion_estimada)   AS mayor_poblacion,
        MIN(c.poblacion_estimada)   AS menor_poblacion
FROM departamento d
JOIN ciudad c ON c.id_departamento = d.id_departamento
WHERE c.poblacion_estimada IS NOT NULL
GROUP BY d.id_departamento, d.nombre
ORDER BY d.nombre;

-- Pregunta 6: Ciudades registradas, con población conocida y suma por departamento colombiano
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

-- Pregunta 6 (apoyo para análisis)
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

-- ============================================================================
-- BLOQUE 5: OPERACIONES DE MANTENIMIENTO (Preguntas 7, 8 y 9)
-- ============================================================================

-- Pregunta 7: Marcar como inactivas las ciudades de Antioquia con población desconocida
-- [ANTES]
SELECT id_ciudad, nombre, poblacion_estimada, activo
FROM ciudad
WHERE id_departamento = (SELECT id_departamento FROM departamento WHERE codigo_iso3166_2 = 'CO-ANT')
ORDER BY nombre;

UPDATE ciudad
SET activo = FALSE
WHERE id_departamento = (SELECT id_departamento FROM departamento WHERE codigo_iso3166_2 = 'CO-ANT')
AND poblacion_estimada IS NULL;

-- [DESPUÉS y CONTROL]
SELECT id_ciudad, nombre, poblacion_estimada, activo
FROM ciudad
WHERE id_departamento = (SELECT id_departamento FROM departamento WHERE codigo_iso3166_2 = 'CO-ANT')
ORDER BY nombre;

SELECT activo, COUNT(*) AS ciudades
FROM ciudad
GROUP BY activo;


-- Pregunta 8: Reactivar las ciudades de Antioquia desactivadas en el requerimiento anterior
-- [ANTES]
SELECT id_ciudad, nombre, poblacion_estimada, activo
FROM ciudad
WHERE id_departamento = (SELECT id_departamento FROM departamento WHERE codigo_iso3166_2 = 'CO-ANT')
ORDER BY nombre;

UPDATE ciudad
SET activo = TRUE
WHERE id_departamento = (SELECT id_departamento FROM departamento WHERE codigo_iso3166_2 = 'CO-ANT')
AND activo = FALSE
AND poblacion_estimada IS NULL;

-- [DESPUÉS y CONTROL]
SELECT id_ciudad, nombre, poblacion_estimada, activo
FROM ciudad
WHERE id_departamento = (SELECT id_departamento FROM departamento WHERE codigo_iso3166_2 = 'CO-ANT')
ORDER BY nombre;

SELECT activo, COUNT(*) AS ciudades
FROM ciudad
GROUP BY activo;


-- Pregunta 9: Retirar y restaurar ciudades de Colombia que empiezan por «San»
--             y tienen población desconocida, en una copia desechable
-- 9.1 Crear copia desechable de la base actual
DROP DATABASE IF EXISTS geografia_copia;
CREATE DATABASE geografia_copia CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

CREATE TABLE geografia_copia.continente   LIKE geografia.continente;
CREATE TABLE geografia_copia.pais         LIKE geografia.pais;
CREATE TABLE geografia_copia.departamento LIKE geografia.departamento;
CREATE TABLE geografia_copia.ciudad       LIKE geografia.ciudad;

ALTER TABLE geografia_copia.pais
ADD CONSTRAINT fk_copia_pais_continente FOREIGN KEY (id_continente)
        REFERENCES geografia_copia.continente (id_continente);
ALTER TABLE geografia_copia.departamento
ADD CONSTRAINT fk_copia_depto_pais FOREIGN KEY (id_pais)
        REFERENCES geografia_copia.pais (id_pais);
ALTER TABLE geografia_copia.ciudad
ADD CONSTRAINT fk_copia_ciudad_departamento FOREIGN KEY (id_departamento)
        REFERENCES geografia_copia.departamento (id_departamento);

INSERT INTO geografia_copia.continente   SELECT * FROM geografia.continente;
INSERT INTO geografia_copia.pais         SELECT * FROM geografia.pais;
INSERT INTO geografia_copia.departamento SELECT * FROM geografia.departamento;
INSERT INTO geografia_copia.ciudad       SELECT * FROM geografia.ciudad;

USE geografia_copia;

-- 9.2 [ANTES] Identificar registros candidatos (distinguiendo palabra «San» de «Santa»)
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

-- 9.3 Crear respaldo con los registros afectados
CREATE TABLE respaldo_ciudades_san AS
SELECT c.*
FROM ciudad c
JOIN departamento d ON d.id_departamento = c.id_departamento
JOIN pais p         ON p.id_pais         = d.id_pais
WHERE p.codigo_iso2 = 'CO'
AND c.nombre LIKE 'San %'
AND c.poblacion_estimada IS NULL;

SELECT * FROM respaldo_ciudades_san;

-- 9.4 Ejecutar DELETE sobre los registros respaldados
DELETE FROM ciudad
WHERE id_ciudad IN (SELECT id_ciudad FROM respaldo_ciudades_san);

-- [DESPUÉS DEL DELETE]
SELECT COUNT(*) AS ciudades_en_copia FROM ciudad;

SELECT COUNT(*) AS retiradas_que_siguen_existiendo
FROM ciudad
WHERE id_ciudad IN (SELECT id_ciudad FROM respaldo_ciudades_san);

SELECT c.id_ciudad, c.nombre AS ciudad, c.poblacion_estimada
FROM ciudad c
JOIN departamento d ON d.id_departamento = c.id_departamento
JOIN pais p         ON p.id_pais         = d.id_pais
WHERE p.codigo_iso2 = 'CO'
AND c.nombre LIKE 'San%';

-- 9.5 Restaurar la copia desde el respaldo y comprobar igualdad con geografia
INSERT INTO ciudad (id_ciudad, id_departamento, codigo_divipola, nombre,
                poblacion_estimada, superficie_km2, activo, anio_referencia)
SELECT id_ciudad, id_departamento, codigo_divipola, nombre,
        poblacion_estimada, superficie_km2, activo, anio_referencia
FROM respaldo_ciudades_san;

-- [DESPUÉS DE RESTAURAR y CONTROL]
SELECT (SELECT COUNT(*) FROM geografia.ciudad)       AS ciudades_geografia,
        (SELECT COUNT(*) FROM geografia_copia.ciudad) AS ciudades_copia,
        (SELECT COUNT(*)
        FROM geografia.ciudad g
        LEFT JOIN geografia_copia.ciudad gc
        ON g.id_ciudad = gc.id_ciudad
        AND g.id_departamento <=> gc.id_departamento
        AND g.codigo_divipola <=> gc.codigo_divipola
        AND g.nombre <=> gc.nombre
        AND g.poblacion_estimada <=> gc.poblacion_estimada
        AND g.superficie_km2 <=> gc.superficie_km2
        AND g.activo <=> gc.activo
        AND g.anio_referencia <=> gc.anio_referencia
        WHERE gc.id_ciudad IS NULL) AS filas_diferentes;

-- Limpieza de bases auxiliares y retorno a la base principal
USE geografia;
DROP DATABASE IF EXISTS geografia_copia;
DROP DATABASE IF EXISTS geografia_original;