-- ============================================================================ --
-- Consultas de análisis sobre la captura 2026-11-18 en catalogo_steam.         --
--                                                                              --
-- Ejecutar desde la raíz del proyecto:  \i sql/4_consultas.sql                   --
-- Cada consulta guarda su resultado en un CSV de reports/ (no se muestra por   --
-- pantalla). Con la base catalogo_steam ya cargada (sql/cargar.sql).           --
-- ============================================================================ --

\encoding UTF8
\pset format csv

-- ---------------------------------------------------------------------------- --
-- Pregunta 1: ¿Qué géneros tienen mejor relación entre éxito y competencia?    --
--                                                                              --
-- Competencia: juegos_totales (todos los juegos del género, con o sin reseñas) --
--              y juegos_con_10_resenas (los que han llegado a tener público).  --
-- Éxito: percentiles 25, 50 y 75 de la puntuación de Wilson (0-100), calculada --
--        solo con los juegos de 10 o más reseñas.                              --
--                                                                              --
-- Cada juego cuenta en todos sus géneros. Los géneros se solapan, así que las  --
-- filas no suman 81.079. Se incluyen los 12 géneros con más de 1.000 juegos.   --
-- ---------------------------------------------------------------------------- --

\o reports/pregunta_1_generos.csv

SELECT g.genero,
       COUNT(*)            AS juegos_totales,
       COUNT(p.puntuacion) AS juegos_con_10_resenas,
       ROUND(PERCENTILE_CONT(0.25) WITHIN GROUP (ORDER BY p.puntuacion)::numeric, 2) AS percentil_25,
       ROUND(PERCENTILE_CONT(0.5)  WITHIN GROUP (ORDER BY p.puntuacion)::numeric, 2) AS mediana_puntuacion,
       ROUND(PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY p.puntuacion)::numeric, 2) AS percentil_75
FROM (
    -- Puntuación de Wilson × 100 por juego: límite inferior del % positivo con 95 % de confianza.
    -- Con menos de 10 reseñas es NULL: el juego cuenta en la competencia, pero no en el éxito.
    SELECT j.appid,
           j.fecha_captura,
           CASE
               WHEN j.resenas_positivas + j.resenas_negativas < 10 THEN NULL
               ELSE 100 * (
                   (j.resenas_positivas::numeric / (j.resenas_positivas + j.resenas_negativas))
                   + 3.8416 / (2 * (j.resenas_positivas + j.resenas_negativas))
                   - 1.96 * SQRT(
                       ((j.resenas_positivas::numeric / (j.resenas_positivas + j.resenas_negativas))
                        * (1 - j.resenas_positivas::numeric / (j.resenas_positivas + j.resenas_negativas))
                        + 3.8416 / (4 * (j.resenas_positivas + j.resenas_negativas)))
                       / (j.resenas_positivas + j.resenas_negativas))
               ) / (1 + 3.8416 / (j.resenas_positivas + j.resenas_negativas))
           END AS puntuacion
    FROM catalogo_steam.juegos j
    WHERE j.fecha_captura = DATE '2026-11-18'
) p
JOIN catalogo_steam.generos g
  ON g.appid = p.appid
 AND g.fecha_captura = p.fecha_captura
WHERE g.genero IN ('Indie', 'Casual', 'Adventure', 'Action', 'Simulation', 'Strategy',
                   'RPG', 'Free To Play', 'Early Access', 'Sports', 'Racing',
                   'Massively Multiplayer')
GROUP BY g.genero
ORDER BY mediana_puntuacion DESC;

\o

-- ---------------------------------------------------------------------------- --
-- Pregunta 2: ¿Cómo ha evolucionado el número de lanzamientos de cada género   --
--             entre 2020 y 2025?                                               --
--                                                                              --
-- Cuenta todos los juegos del género, con o sin reseñas, por año de            --
-- lanzamiento. Cada juego cuenta en todos sus géneros, así que las filas no    --
-- suman el total de cada año. Se incluyen los mismos 12 géneros que en la 1.   --
-- ---------------------------------------------------------------------------- --

\o reports/pregunta_2_lanzamientos.csv

SELECT g.genero,
       COUNT(*) FILTER (WHERE EXTRACT(YEAR FROM j.fecha_lanzamiento) = 2020) AS lanzamientos_2020,
       COUNT(*) FILTER (WHERE EXTRACT(YEAR FROM j.fecha_lanzamiento) = 2021) AS lanzamientos_2021,
       COUNT(*) FILTER (WHERE EXTRACT(YEAR FROM j.fecha_lanzamiento) = 2022) AS lanzamientos_2022,
       COUNT(*) FILTER (WHERE EXTRACT(YEAR FROM j.fecha_lanzamiento) = 2023) AS lanzamientos_2023,
       COUNT(*) FILTER (WHERE EXTRACT(YEAR FROM j.fecha_lanzamiento) = 2024) AS lanzamientos_2024,
       COUNT(*) FILTER (WHERE EXTRACT(YEAR FROM j.fecha_lanzamiento) = 2025) AS lanzamientos_2025
FROM catalogo_steam.juegos j
JOIN catalogo_steam.generos g
  ON g.appid = j.appid
 AND g.fecha_captura = j.fecha_captura
WHERE j.fecha_captura = DATE '2026-11-18'
  AND g.genero IN ('Indie', 'Casual', 'Adventure', 'Action', 'Simulation', 'Strategy',
                   'RPG', 'Free To Play', 'Early Access', 'Sports', 'Racing',
                   'Massively Multiplayer')
GROUP BY g.genero
ORDER BY lanzamientos_2025 DESC;

\o

-- ---------------------------------------------------------------------------- --
-- Pregunta 3: ¿Qué rango de precio tiene mejor éxito en cada género?           --
--                                                                              --
-- Rangos según el precio base en la tienda de España: gratis, menos de 5 €,    --
-- de 5 a 9,99 €, de 10 a 19,99 €, de 20 a 29,99 € y 30 € o más.               --
-- Se excluyen los 69 juegos sin precio. Éxito: mediana de la puntuación de     --
-- Wilson (0-100) de los juegos con 10 o más reseñas. Cada juego cuenta en      --
-- todos sus géneros.                                                           --
-- ---------------------------------------------------------------------------- --

\o reports/pregunta_3_precio.csv

SELECT g.genero,
       CASE
           WHEN p.precio_base_centimos = 0    THEN '0. Gratis'
           WHEN p.precio_base_centimos < 500  THEN '1. Menos de 5 €'
           WHEN p.precio_base_centimos < 1000 THEN '2. De 5 a 9,99 €'
           WHEN p.precio_base_centimos < 2000 THEN '3. De 10 a 19,99 €'
           WHEN p.precio_base_centimos < 3000 THEN '4. De 20 a 29,99 €'
           ELSE '5. 30 € o más'
       END AS rango_precio,
       COUNT(*)            AS juegos_totales,
       COUNT(p.puntuacion) AS juegos_con_10_resenas,
       ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY p.puntuacion)::numeric, 2) AS mediana_puntuacion
FROM (
    SELECT j.appid,
           j.fecha_captura,
           j.precio_base_centimos,
           CASE
               WHEN j.resenas_positivas + j.resenas_negativas < 10 THEN NULL
               ELSE 100 * (
                   (j.resenas_positivas::numeric / (j.resenas_positivas + j.resenas_negativas))
                   + 3.8416 / (2 * (j.resenas_positivas + j.resenas_negativas))
                   - 1.96 * SQRT(
                       ((j.resenas_positivas::numeric / (j.resenas_positivas + j.resenas_negativas))
                        * (1 - j.resenas_positivas::numeric / (j.resenas_positivas + j.resenas_negativas))
                        + 3.8416 / (4 * (j.resenas_positivas + j.resenas_negativas)))
                       / (j.resenas_positivas + j.resenas_negativas))
               ) / (1 + 3.8416 / (j.resenas_positivas + j.resenas_negativas))
           END AS puntuacion
    FROM catalogo_steam.juegos j
    WHERE j.fecha_captura = DATE '2026-11-18'
      AND j.precio_base_centimos IS NOT NULL
) p
JOIN catalogo_steam.generos g
  ON g.appid = p.appid
 AND g.fecha_captura = p.fecha_captura
WHERE g.genero IN ('Indie', 'Casual', 'Adventure', 'Action', 'Simulation', 'Strategy',
                   'RPG', 'Free To Play', 'Early Access', 'Sports', 'Racing',
                   'Massively Multiplayer')
GROUP BY g.genero, rango_precio
ORDER BY g.genero, rango_precio;

\o

-- ---------------------------------------------------------------------------- --
-- Pregunta 4a: ¿Qué modos de juego, realidad virtual y contenido de la         --
--              comunidad se asocian con un mayor éxito?                        --
--                                                                              --
-- Compara los juegos que tienen cada característica con los que no.            --
--   Un jugador:    Single-player                                               --
--   Multijugador:  Multi-player                                                --
--   Cooperativo:   Co-op, Online Co-op, Shared/Split Screen Co-op, LAN Co-op   --
--   Competitivo:   PvP, Online PvP, Shared/Split Screen PvP, LAN PvP           --
--   Realidad virtual:  VR Only, VR Supported                                   --
--   Contenido de la comunidad: Steam Workshop, Includes level editor           --
-- Se excluyen los 51 juegos sin categorías. Un juego puede tener varias        --
-- características, así que cuenta en varias filas.                             --
-- ---------------------------------------------------------------------------- --

\o reports/pregunta_4a_caracteristicas.csv

SELECT v.caracteristica,
       CASE WHEN v.tiene THEN 'Con' ELSE 'Sin' END AS grupo,
       COUNT(*)            AS juegos_totales,
       COUNT(t.puntuacion) AS juegos_con_10_resenas,
       ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY t.puntuacion)::numeric, 2) AS mediana_puntuacion
FROM (
    SELECT w.appid,
           w.puntuacion,
           COUNT(*) FILTER (WHERE c.categoria = 'Single-player') > 0 AS un_jugador,
           COUNT(*) FILTER (WHERE c.categoria = 'Multi-player') > 0  AS multijugador,
           COUNT(*) FILTER (WHERE c.categoria IN ('Co-op', 'Online Co-op',
                            'Shared/Split Screen Co-op', 'LAN Co-op')) > 0 AS cooperativo,
           COUNT(*) FILTER (WHERE c.categoria IN ('PvP', 'Online PvP',
                            'Shared/Split Screen PvP', 'LAN PvP')) > 0 AS competitivo,
           COUNT(*) FILTER (WHERE c.categoria IN ('VR Only', 'VR Supported')) > 0 AS realidad_virtual,
           COUNT(*) FILTER (WHERE c.categoria IN ('Steam Workshop',
                            'Includes level editor')) > 0 AS contenido_comunidad
    FROM (
        SELECT j.appid,
               j.fecha_captura,
               CASE
                   WHEN j.resenas_positivas + j.resenas_negativas < 10 THEN NULL
                   ELSE 100 * (
                       (j.resenas_positivas::numeric / (j.resenas_positivas + j.resenas_negativas))
                       + 3.8416 / (2 * (j.resenas_positivas + j.resenas_negativas))
                       - 1.96 * SQRT(
                           ((j.resenas_positivas::numeric / (j.resenas_positivas + j.resenas_negativas))
                            * (1 - j.resenas_positivas::numeric / (j.resenas_positivas + j.resenas_negativas))
                            + 3.8416 / (4 * (j.resenas_positivas + j.resenas_negativas)))
                           / (j.resenas_positivas + j.resenas_negativas))
                   ) / (1 + 3.8416 / (j.resenas_positivas + j.resenas_negativas))
               END AS puntuacion
        FROM catalogo_steam.juegos j
        WHERE j.fecha_captura = DATE '2026-11-18'
    ) w
    JOIN catalogo_steam.categorias c
      ON c.appid = w.appid
     AND c.fecha_captura = w.fecha_captura
    GROUP BY w.appid, w.puntuacion
) t
CROSS JOIN LATERAL (VALUES ('Un jugador',                 t.un_jugador),
                           ('Multijugador',               t.multijugador),
                           ('Cooperativo',                t.cooperativo),
                           ('Competitivo',                t.competitivo),
                           ('Realidad virtual',           t.realidad_virtual),
                           ('Contenido de la comunidad',  t.contenido_comunidad)
                   ) AS v(caracteristica, tiene)
GROUP BY v.caracteristica, v.tiene
ORDER BY v.caracteristica, v.tiene DESC;

\o

-- ---------------------------------------------------------------------------- --
-- Pregunta 4b: ¿Qué idiomas son los más usados y cuáles se asocian con más     --
--              éxito?                                                          --
--                                                                              --
-- Uso: juegos_totales, número de juegos que tienen textos en ese idioma.       --
-- Éxito: mediana de la puntuación de Wilson (0-100) de los juegos con 10 o más --
-- reseñas. Se incluyen los idiomas con 1.000 juegos o más. Un juego cuenta en  --
-- todos sus idiomas. Se excluyen los 1.842 juegos sin filas en idiomas.        --
-- ---------------------------------------------------------------------------- --

\o reports/pregunta_4b_idiomas.csv

SELECT i.idioma,
       COUNT(*)            AS juegos_totales,
       COUNT(w.puntuacion) AS juegos_con_10_resenas,
       COUNT(*) FILTER (WHERE i.audio) AS juegos_con_doblaje,
       ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY w.puntuacion)::numeric, 2) AS mediana_puntuacion
FROM (
    SELECT j.appid,
           j.fecha_captura,
           CASE
               WHEN j.resenas_positivas + j.resenas_negativas < 10 THEN NULL
               ELSE 100 * (
                   (j.resenas_positivas::numeric / (j.resenas_positivas + j.resenas_negativas))
                   + 3.8416 / (2 * (j.resenas_positivas + j.resenas_negativas))
                   - 1.96 * SQRT(
                       ((j.resenas_positivas::numeric / (j.resenas_positivas + j.resenas_negativas))
                        * (1 - j.resenas_positivas::numeric / (j.resenas_positivas + j.resenas_negativas))
                        + 3.8416 / (4 * (j.resenas_positivas + j.resenas_negativas)))
                       / (j.resenas_positivas + j.resenas_negativas))
               ) / (1 + 3.8416 / (j.resenas_positivas + j.resenas_negativas))
           END AS puntuacion
    FROM catalogo_steam.juegos j
    WHERE j.fecha_captura = DATE '2026-11-18'
) w
JOIN catalogo_steam.idiomas i
  ON i.appid = w.appid
 AND i.fecha_captura = w.fecha_captura
GROUP BY i.idioma
HAVING COUNT(*) >= 1000
ORDER BY juegos_totales DESC;

\o

\pset format aligned