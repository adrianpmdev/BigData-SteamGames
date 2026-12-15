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