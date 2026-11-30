-- ============================================================================ --
-- Carga de la captura 2026-11-18 en catalogo_steam.                            --
--                                                                              --
-- Ejecutar desde la raíz del proyecto:  \i sql/cargar.sql                      --
-- Borra antes las filas de esa captura y las vuelve a cargar en una            --
-- transacción. Las demás capturas no se tocan.                                 --
-- ============================================================================ --

\set ON_ERROR_STOP on
BEGIN;

-- ---------------------------------------------------------------------------- --
-- Borrado de la captura, en orden inverso a las claves foráneas                --
-- ---------------------------------------------------------------------------- --

DELETE FROM catalogo_steam.etiquetas  WHERE fecha_captura = DATE '2026-11-18';
DELETE FROM catalogo_steam.idiomas    WHERE fecha_captura = DATE '2026-11-18';
DELETE FROM catalogo_steam.categorias WHERE fecha_captura = DATE '2026-11-18';
DELETE FROM catalogo_steam.generos    WHERE fecha_captura = DATE '2026-11-18';
DELETE FROM catalogo_steam.excluidos  WHERE fecha_captura = DATE '2026-11-18';
DELETE FROM catalogo_steam.juegos     WHERE fecha_captura = DATE '2026-11-18';

-- ---------------------------------------------------------------------------- --
-- Importación desde data/processed/2026-11-18/csv/, empezando por juegos       --
-- ---------------------------------------------------------------------------- --

\copy catalogo_steam.juegos (appid, fecha_captura, nombre, fecha_lanzamiento, resenas_positivas, resenas_negativas, precio_base_centimos, archivo_origen, registro_origen) FROM 'data/processed/2026-11-18/csv/juegos.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy catalogo_steam.excluidos (appid, fecha_captura, nombre, motivo, detalle, archivo_origen, registro_origen) FROM 'data/processed/2026-11-18/csv/excluidos.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy catalogo_steam.generos (appid, fecha_captura, genero) FROM 'data/processed/2026-11-18/csv/generos.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy catalogo_steam.categorias (appid, fecha_captura, categoria) FROM 'data/processed/2026-11-18/csv/categorias.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy catalogo_steam.etiquetas (appid, fecha_captura, etiqueta) FROM 'data/processed/2026-11-18/csv/etiquetas.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy catalogo_steam.idiomas (appid, fecha_captura, idioma, audio) FROM 'data/processed/2026-11-18/csv/idiomas.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')

COMMIT;