-- ============================================================================ --
-- Comprobaciones de la carga de la captura 2026-11-18 en catalogo_steam.       --
--                                                                              --
-- Ejecutar desde la raíz del proyecto:  \i sql/comprobar_carga.sql             --
-- ============================================================================ --

-- ---------------------------------------------------------------------------- --
-- Filas por tabla                                                              --
-- Esperado: juegos 81.079; excluidos 203; generos 236.231; categorias 392.094; --
-- etiquetas 1.344.486; idiomas 333.369.                                        --
-- ---------------------------------------------------------------------------- --

SELECT 'juegos' AS tabla, COUNT(*) AS filas FROM catalogo_steam.juegos
UNION ALL SELECT 'excluidos', COUNT(*) FROM catalogo_steam.excluidos
UNION ALL SELECT 'generos', COUNT(*) FROM catalogo_steam.generos
UNION ALL SELECT 'categorias', COUNT(*) FROM catalogo_steam.categorias
UNION ALL SELECT 'etiquetas', COUNT(*) FROM catalogo_steam.etiquetas
UNION ALL SELECT 'idiomas', COUNT(*) FROM catalogo_steam.idiomas;

-- ---------------------------------------------------------------------------- --
-- Conteo de origen: juegos + excluidos frente a las líneas del RAW             --
-- Origen: data/raw/2026-11-18/juegos_fichas.jsonl, 81.282 líneas.              --
-- Esperado: diferencia 0.                                                      --
-- ---------------------------------------------------------------------------- --

SELECT (SELECT COUNT(*) FROM catalogo_steam.juegos)
     + (SELECT COUNT(*) FROM catalogo_steam.excluidos) AS total_destino,
       81282 AS total_origen,
       (SELECT COUNT(*) FROM catalogo_steam.juegos)
     + (SELECT COUNT(*) FROM catalogo_steam.excluidos) - 81282 AS diferencia;

-- ---------------------------------------------------------------------------- --
-- Valores relevantes de la captura                                             --
-- Esperado: positivas 63.611.067; negativas 12.163.421.                        --
-- Esperado: sin precio 69; gratis 12.795.                                      --
-- ---------------------------------------------------------------------------- --

SELECT SUM(resenas_positivas) AS resenas_positivas,
       SUM(resenas_negativas) AS resenas_negativas,
       COUNT(*) FILTER (WHERE precio_base_centimos IS NULL) AS sin_precio,
       COUNT(*) FILTER (WHERE precio_base_centimos = 0) AS gratis
FROM catalogo_steam.juegos
WHERE fecha_captura = DATE '2026-11-18';

-- ---------------------------------------------------------------------------- --
-- Procedencia de un juego: Valheim, appid 892970                               --
-- Esperado: precio 2999; 528201 positivas; registro_origen 1713.               --
-- ---------------------------------------------------------------------------- --

SELECT appid, nombre, precio_base_centimos, resenas_positivas,
       archivo_origen, registro_origen
FROM catalogo_steam.juegos
WHERE appid = 892970 AND fecha_captura = DATE '2026-11-18';

-- ---------------------------------------------------------------------------- --
-- Prueba de transacción: cambio temporal y ROLLBACK                            --
-- Dentro de la transacción el precio debe ser 1. Tras ROLLBACK, 2999.          --
-- ---------------------------------------------------------------------------- --

BEGIN;

UPDATE catalogo_steam.juegos
SET precio_base_centimos = 1
WHERE appid = 892970 AND fecha_captura = DATE '2026-11-18';

SELECT precio_base_centimos AS precio_dentro_transaccion
FROM catalogo_steam.juegos
WHERE appid = 892970 AND fecha_captura = DATE '2026-11-18';

ROLLBACK;

SELECT precio_base_centimos AS precio_tras_rollback
FROM catalogo_steam.juegos
WHERE appid = 892970 AND fecha_captura = DATE '2026-11-18';