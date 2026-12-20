-- ============================================================================ --
-- Indicador de la Tarea 4.4: mediana de la puntuación de Wilson de los juegos  --
-- Indie, captura 2026-11-18.                                                   --
--                                                                              --
-- Puntuación de Wilson × 100: límite inferior del % positivo con 95 % de       --
-- confianza (escala 0-100). Solo juegos con 10 o más reseñas.                  --
-- Resultado esperado: 36.591 juegos y mediana 70,21.                           --
--                                                                              --
-- Ejecutar desde la raíz del proyecto:  \i sql/5_indicadores.sql                 --
-- Guarda el resultado en reports/mediana_wilson_indie.csv.                     --
-- ============================================================================ --

\encoding UTF8
\pset format csv
\o reports/mediana_wilson_indie.csv

SELECT p.fecha_captura,
       g.genero,
       COUNT(p.puntuacion) AS juegos_con_10_resenas,
       ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY p.puntuacion)::numeric, 2) AS mediana_wilson
FROM (
    SELECT j.appid,
           j.fecha_captura,
           100 * (
               (j.resenas_positivas::numeric / (j.resenas_positivas + j.resenas_negativas))
               + 3.8416 / (2 * (j.resenas_positivas + j.resenas_negativas))
               - 1.96 * SQRT(
                   ((j.resenas_positivas::numeric / (j.resenas_positivas + j.resenas_negativas))
                    * (1 - j.resenas_positivas::numeric / (j.resenas_positivas + j.resenas_negativas))
                    + 3.8416 / (4 * (j.resenas_positivas + j.resenas_negativas)))
                   / (j.resenas_positivas + j.resenas_negativas))
           ) / (1 + 3.8416 / (j.resenas_positivas + j.resenas_negativas)) AS puntuacion
    FROM catalogo_steam.juegos j
    WHERE j.fecha_captura = DATE '2026-11-18'
      AND j.resenas_positivas + j.resenas_negativas >= 10
) p
JOIN catalogo_steam.generos g
  ON g.appid = p.appid
 AND g.fecha_captura = p.fecha_captura
WHERE g.genero = 'Indie'
GROUP BY p.fecha_captura, g.genero;

\o
\pset format aligned