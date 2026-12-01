USE geografia;

-- Pregunta 1
SELECT nombre AS pais_o_territorio,
        codigo_iso2,
        codigo_iso3
FROM pais
WHERE CONCAT(' ', nombre, ' ') LIKE '% Isla %'
ORDER BY nombre;

-- Pregunta 2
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

-- Paso común C1 (se ejecuta aparte, después de que ya existe la tabla)
ALTER TABLE ciudad
ADD COLUMN poblacion_estimada INT UNSIGNED NULL
CHECK (poblacion_estimada >= 0);

-- Paso común C2 (otra instrucción independiente)
ALTER TABLE ciudad
ADD COLUMN superficie_km2 DECIMAL(10,2) NULL
CHECK (superficie_km2 > 0);