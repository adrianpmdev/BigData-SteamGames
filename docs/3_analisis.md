# Modelado y análisis con SQL

1. [Modelar (Tarea 4.1)](#1-modelar-tarea-41)
2. [Cargar (Tarea 4.2)](#2-cargar-tarea-42)
3. [Analizar (Tarea 4.3)](#3-analizar-los-datos-con-sql-tarea-43)
4. [Interpretar y presentar una medida (Tarea 4.4)](#4-interpretar-y-presentar-una-medida-tarea-44)

<br><br>

## 1. Modelar (Tarea 4.1)

Cómo se organizan las tablas preparadas en PostgreSQL y por qué.

Parte del diseño de la [Tarea 3.1](2_preparacion.md#1-entender-tarea-31) y de las tablas validadas en la [Tarea 3.4](2_preparacion.md#4-validar-y-guardar-tarea-34), en `data/processed/2026-11-18/`. Código: `sql/1_esquema.sql`, en el esquema `catalogo_steam`.

### Diagrama

![Modelo de datos](Tablas.jpg)

### Conceptos del modelo

| Concepto | En nuestro modelo |
|---|---|
| **Entidad o tabla** | `juegos`, sus cuatro tablas hijas (`generos`, `categorias`, `etiquetas`, `idiomas`) y `excluidos`. |
| **Unidad de observación** | Un juego en una captura, o un valor de un juego en una captura. |
| **Clave primaria** | `(appid, fecha_captura)` en `juegos` y `excluidos`. `(appid, fecha_captura, valor)` en las tablas hijas. |
| **Clave foránea** | Cada tabla hija apunta a `juegos` por `(appid, fecha_captura)`. |
| **Tipo de dato** | `INTEGER`, `DATE`, `TEXT` y `BOOLEAN`, según el valor de la fuente. |
| **Restricción** | `NOT NULL`, `PRIMARY KEY`, `FOREIGN KEY`, `UNIQUE` y `CHECK` sacados de las reglas de la preparación. |

### Tablas

| Tabla | Cada fila | Filas (captura 2026-11-18) | Clave primaria | Clave foránea |
|---|---|---|---|---|
| `juegos` | Un juego en una captura | 81.079 | `(appid, fecha_captura)` | — |
| `generos` | Un género oficial de un juego | 236.231 | `(appid, fecha_captura, genero)` | `(appid, fecha_captura)` → `juegos` |
| `categorias` | Una característica de un juego (Single-player, Co-op…) | 392.094 | `(appid, fecha_captura, categoria)` | `(appid, fecha_captura)` → `juegos` |
| `etiquetas` | Una etiqueta de la comunidad de un juego | 1.344.486 | `(appid, fecha_captura, etiqueta)` | `(appid, fecha_captura)` → `juegos` |
| `idiomas` | Un idioma de los textos de un juego, con si también está doblado a ese idioma | 333.369 | `(appid, fecha_captura, idioma)` | `(appid, fecha_captura)` → `juegos` |
| `excluidos` | Un juego apartado en la preparación, con su motivo | 203 | `(appid, fecha_captura)` | — |

Las columnas de cada tabla son las de su Parquet y en el mismo orden. Su significado está en el [diseño de la Tarea 3.1](2_preparacion.md#tabla-de-salida-juegos).

### Tipos de datos

| Tipo | Columnas | Motivo |
|---|---|---|
| `INTEGER` | `appid`, `resenas_positivas`, `resenas_negativas`, `precio_base_centimos`, `registro_origen` | Son números enteros. El mayor es el `appid` 5.160.840, muy lejos del límite de `INTEGER` (2.147 millones). El precio va en céntimos para no usar decimales. |
| `DATE` | `fecha_captura`, `fecha_lanzamiento` | Permite agrupar por año y mes y restar fechas (antigüedad del juego en la captura). La fuente no trae hora. |
| `TEXT` | `nombre`, `genero`, `categoria`, `etiqueta`, `idioma`, `motivo`, `detalle`, `archivo_origen` | Textos de longitud variable sin un máximo fijo en la fuente. |
| `BOOLEAN` | `audio` | Solo tiene dos valores: el juego también está doblado a ese idioma o no. |

### Campos obligatorios

| Campo | Obligatorio | Motivo |
|---|---|---|
| Todos salvo `precio_base_centimos` | Sí (`NOT NULL`) | La validación de la [Tarea 3.4](2_preparacion.md#controles) confirma 0 nulos. |
| `precio_base_centimos` | No | 69 juegos no se pueden comprar sueltos (retirados o solo en ediciones). El nulo representa que no hay un precio real. Los 12.795 juegos gratis tienen 0, no nulo. |

### Restricciones

| Restricción | Tablas | Regla | Motivo según la fuente |
|---|---|---|---|
| Juego por captura | `juegos`, `excluidos` | `PRIMARY KEY (appid, fecha_captura)` | `appid` no se repite en la captura. `fecha_captura` permite guardar otra captura sin cambiar el modelo. |
| Valor por juego | Tablas hijas | `PRIMARY KEY (appid, fecha_captura, valor)` | Un juego no repite género, categoría, etiqueta ni idioma. |
| Juego existente | Tablas hijas | `FOREIGN KEY (appid, fecha_captura)` → `juegos` | No puede haber valores de un juego que no está en `juegos`. |
| Línea única | `juegos`, `excluidos` | `UNIQUE (archivo_origen, registro_origen)` | Cada línea del RAW da un solo registro. |
| Identificador válido | `juegos`, `excluidos` | `appid > 0` | Steam numera los juegos desde 1. |
| Periodo | `juegos` | `fecha_lanzamiento` entre el 01/01/2020 y el 31/12/2025 | Es el periodo del proyecto. |
| Ya lanzado | `juegos` | `fecha_lanzamiento <= fecha_captura` | La preparación solo deja juegos lanzados. |
| Cantidades | `juegos` | Reseñas ≥ 0 y precio nulo o ≥ 0 | No existen reseñas ni precios negativos. |
| Motivo conocido | `excluidos` | `motivo` en `fuera_periodo`, `no_es_juego` o `precio_anomalo` | Son los tres motivos de las reglas de la [Tarea 3.3](2_preparacion.md#reglas). |
| Textos limpios | Todas | Sin vacíos ni espacios al principio o al final | La preparación limpia nombres y valores. Así un mismo valor no cuenta como dos. |
| Archivo de la captura | `juegos`, `excluidos` | `archivo_origen` empieza por `data/raw/<fecha_captura>/` | La ruta y la fecha de captura no se pueden contradecir. |

### Procedencia

Cada registro se puede localizar en su línea del archivo original.

| Columna | Tablas | Qué guarda | Ejemplo (Valheim, 892970) |
|---|---|---|---|
| `fecha_captura` | Todas | Fecha de la carpeta de la captura | `2026-11-18` |
| `archivo_origen` | `juegos`, `excluidos` | Ruta del archivo RAW | `data/raw/2026-11-18/juegos_fichas.jsonl` |
| `registro_origen` | `juegos`, `excluidos` | Línea del juego en ese archivo, contada desde 0 | `1713` (línea 1714 en un editor) |

Las tablas hijas llegan a su línea a través de `(appid, fecha_captura)` en `juegos`.

### Decisiones

| Decisión | Alternativa descartada | Motivo |
|---|---|---|
| Varias tablas | Una sola tabla | Géneros, categorías, etiquetas e idiomas tienen varios valores por juego. En una tabla habría que guardar listas, que no se pueden agrupar ni llevar clave. |
| Tabla `excluidos` | No cargar los apartados | Conserva el motivo y la procedencia de los 203 juegos apartados. `juegos` + `excluidos` suman las 81.282 líneas del RAW. |
| `fecha_captura` en la clave | Clave solo con `appid` | Una nueva captura se suma sin borrar la anterior y sin cambiar el modelo. Las consultas de este proyecto filtran por la captura `2026-11-18`. |
| Procedencia en cada fila | Tabla aparte de archivos con un identificador | Cada captura sale de un solo archivo, así que esa tabla solo tendría una fila por captura. |
| Valores como texto | Tablas de catálogo con identificador (`genero_id`…) | El texto ya identifica el valor: 30 géneros, 63 categorías, 429 etiquetas y 103 idiomas, sin variantes. Un identificador solo añadiría un JOIN a cada consulta. |
| Índices por `fecha_captura` y valor | Solo las claves primarias | Las consultas agrupan por género, categoría, etiqueta, idioma o fecha dentro de una captura. |

<br><br>

## 2. Cargar (Tarea 4.2)

Carga de la captura `2026-11-18` en PostgreSQL con `psql`, en la base y el esquema `catalogo_steam`, sobre las tablas de `sql/1_esquema.sql`.

### Procedimiento

Desde la terminal, en la raíz del proyecto, conectar a la base:

    psql -U postgres -d catalogo_steam

Ya conectado en `psql`, ejecutar desde la raíz del proyecto:

    \i sql/1_esquema.sql           -- solo la primera vez
    \i sql/2_cargar.sql
    \i sql/3_comprobar_carga.sql

Las credenciales se introducen en `psql` al conectar y no aparecen en el repositorio.

### Estrategia de carga

- Cada fila lleva su `fecha_captura`, que forma parte de la clave primaria. Una captura nueva se añade sin tocar las anteriores, así que el histórico se conserva.
- Repetir la misma captura: `2_cargar.sql` borra antes las filas de esa fecha en orden de dependencias y vuelve a importar todo en una transacción. No quedan duplicados ni cargas a medias.
- Lo que se sustituye: solo la versión anterior de esa misma `fecha_captura`. Si hubiera que conservarla, habría que archivarla antes o usar otra fecha.

### Comprobaciones

| Comprobación | Esperado | Obtenido |
|---|---|---|
| Filas de `juegos` | 81.079 | 81.079 |
| Filas de `excluidos` | 203 | 203 |
| Filas de `generos` | 236.231 | 236.231 |
| Filas de `categorias` | 392.094 | 392.094 |
| Filas de `etiquetas` | 1.344.486 | 1.344.486 |
| Filas de `idiomas` | 333.369 | 333.369 |
| `juegos` + `excluidos` frente a líneas del RAW | 81.282, diferencia 0 | 81.282, diferencia 0 |
| Suma de reseñas positivas | 63.611.067 | 63.611.067 |
| Suma de reseñas negativas | 12.163.421 | 12.163.421 |
| Juegos sin precio / gratis | 69 / 12.795 | 69 / 12.795 |
| Valheim, appid 892970 | precio 2999; 528201 positivas; línea 1713 | precio 2999; 528201 positivas; línea 1713 |

No hay diferencias que justificar: todos los valores coinciden con los esperados.

### Prueba de transacción

| Momento | Precio (céntimos) |
|---|---|
| Dentro de la transacción | 1 |
| Tras `ROLLBACK` | 2999 |

<br><br>

## 3. Analizar los datos con SQL (Tarea 4.3)

Se han realizado cinco consultas SQL para responder a las preguntas del proyecto sobre los videojuegos de Steam lanzados entre 2020 y 2025. El análisis utiliza la captura del 18/11/2026 y las tablas preparadas en PostgreSQL. Para medir la recepción de los juegos se utiliza la puntuación de Wilson, considerando únicamente los títulos con al menos 10 reseñas.

Las consultas están en `sql/4_consultas.sql`. Cada una guarda su resultado en un CSV de `reports/`. Para regenerarlos, desde la raíz del proyecto y con la base cargada, ejecutar en `psql`:

    \i sql/4_consultas.sql

| Consulta | Pregunta | Resultado exportado |
|---|---|---|
| 1 | Géneros: éxito y competencia | `reports/pregunta_1_generos.csv` |
| 2 | Lanzamientos por género y año | `reports/pregunta_2_lanzamientos.csv` |
| 3 | Rango de precio y éxito por género | `reports/pregunta_3_precio.csv` |
| 4a | Modos de juego, realidad virtual y contenido de la comunidad | `reports/pregunta_4a_caracteristicas.csv` |
| 4b | Idiomas más usados y su éxito | `reports/pregunta_4b_idiomas.csv` |

### 3.1. ¿Qué géneros tienen mejor relación entre éxito y competencia?

Se compara el número de juegos de cada género con su mediana de puntuación de Wilson. Indie presenta la mediana más alta, con 70,21 puntos, seguido de Adventure (69,58) y RPG (69,39). Sin embargo, Indie también es el género con mayor competencia, con 57.977 juegos registrados. En el extremo inferior se encuentra Massively Multiplayer, cuya mediana es de 54,12 puntos.

Estos resultados muestran que algunos géneros tienen una recepción más favorable, pero también que una buena puntuación no implica necesariamente una menor competencia.

### 3.2. ¿Cómo ha evolucionado el número de lanzamientos de cada género entre 2020 y 2025?

Se contabilizan los lanzamientos por género y año, incluyendo los juegos independientemente de sus reseñas. Indie es el género con más lanzamientos durante todo el periodo, pasando de 6.908 en 2020 a 14.535 en 2025. También se observa un crecimiento importante en Casual, Adventure y Action.

El aumento de lanzamientos indica una expansión de la oferta de videojuegos en estos géneros, aunque también puede implicar una mayor competencia.

**Validación independiente:** se han contado los juegos Indie por año a partir de los CSV preparados `juegos.csv` y `generos.csv`, relacionándolos por `appid` y `fecha_captura`. Los seis resultados coinciden con la consulta SQL, sin diferencias.

### 3.3. ¿Qué rango de precio tiene mejor éxito en cada género?

Se agrupan los juegos por género y por seis rangos de precio, utilizando el precio base de la tienda española en la captura. Se excluyen los 69 juegos sin precio disponible.

El rango de 20 a 29,99 € presenta la mediana de Wilson más alta en la mayoría de los géneros. Por ejemplo, alcanza 77,72 puntos en Adventure, 76,98 en Indie y 74,83 en RPG. En Racing y Sports destaca el rango de 10 a 19,99 €.

Esto muestra una asociación entre determinados rangos de precio y una mejor recepción de los usuarios. No obstante, la puntuación de Wilson mide la valoración mediante reseñas, no las ventas ni la rentabilidad.

### 3.4. ¿Qué características de diseño se asocian con un mayor éxito?

Se comparan las medianas de Wilson de los juegos con y sin determinadas características: un jugador, multijugador, cooperativo, competitivo, realidad virtual y contenido de la comunidad. Se excluyen los 51 juegos sin categorías.

Las diferencias más positivas aparecen en los juegos de un jugador (70,02 frente a 60,98 puntos) y en los que incluyen contenido de la comunidad (77,96 frente a 69,08). En cambio, las características multijugador, cooperativa, competitiva y de realidad virtual presentan medianas inferiores a las de los juegos sin ellas.

Los resultados muestran asociaciones descriptivas, pero no permiten afirmar que estas características causen un mayor o menor éxito.

### 3.5. ¿Qué idiomas son los más usados y cuáles se asocian con más éxito?

Se contabilizan los juegos que incluyen textos en cada idioma y se calcula su mediana de Wilson. Se consideran los idiomas presentes en al menos 1.000 juegos y se excluyen los 1.842 juegos sin registros de idiomas.

English es el idioma más extendido, con 75.135 juegos, aunque su mediana es de 69,90 puntos. Entre los idiomas con medianas más elevadas destacan Portuguese - Brazil (74,28), Traditional Chinese (73,89) y Japanese (73,82).

La presencia de un idioma no garantiza un mayor éxito, pero los resultados permiten identificar diferencias de recepción entre los idiomas disponibles. Un juego puede aparecer en varios idiomas, por lo que los grupos no son independientes.

### 3.6. Comprobación de los JOIN

Las cinco consultas unen `juegos` con una tabla hija por `appid` y `fecha_captura`. Se comprueba que la unión no pierde ni duplica filas.

| Tabla | Filas | Filas tras unir con `juegos` | Juegos sin filas en la tabla | Consultas |
|---|---|---|---|---|
| `generos` | 236.231 | 236.231 | 50 | 1, 2 y 3 |
| `categorias` | 392.094 | 392.094 | 51 | 4a |
| `idiomas` | 333.369 | 333.369 | 1.842 | 4b |

- **No se pierden filas:** cada fila de una tabla hija tiene su juego en `juegos`, por la clave foránea.
- **No se duplican filas:** la clave de `juegos` es única por captura y las consultas filtran una sola captura.
- **Los juegos sin filas** quedan fuera de la consulta que usa esa tabla. Son los mismos que la preparación ya contaba como sin dato.
- **Un juego en varios géneros** aparece una vez por género. No es una duplicación inesperada, es la unidad de observación de las tablas hijas.
- **Cuadre de la consulta 1:** la suma de `juegos_totales` de los 12 géneros es 236.099, igual que las filas de `generos` de esos 12 géneros.

### 3.7. Operaciones SQL usadas y no usadas

| Operación | Uso | Motivo |
|---|---|---|
| `WHERE` | Sí | Fija la captura, los 12 géneros principales y los juegos con precio. |
| `JOIN` | Sí | Une `juegos` con `generos`, `categorias` e `idiomas`. |
| `COUNT` y `PERCENTILE_CONT` | Sí | Miden la competencia y la mediana de la puntuación. |
| `GROUP BY` y `HAVING` | Sí | Agrupan por género, rango de precio, característica e idioma. `HAVING` deja los idiomas con 1.000 juegos o más. |
| `AVG` | No | Se usa la mediana. Las reseñas están muy concentradas y la media representa peor al juego típico. |
| `SUM`, `MIN` y `MAX` | No | Sumar reseñas daría peso a unos pocos juegos (Call of Duty suma 812.352) y los extremos dependen de un solo juego. Ninguna pregunta los necesita. |
| `LEFT JOIN` | No | No hace falta porque cada fila hija tiene su juego. Los juegos sin género, categoría o idioma se excluyen a propósito de cada pregunta. |
| `UNION` | No | Cada pregunta se responde con una sola consulta. |
| `INSERT`, `UPDATE` y `DELETE` | No | El análisis solo lee datos. Las escrituras están en la carga y en la prueba de transacción de la sección 2. |
| Vista (`CREATE VIEW`) | No | Una consulta convencional basta para este análisis. |

### 3.8. Consideraciones generales

Las consultas permiten observar tendencias en el catálogo de Steam y comparar géneros, precios y características de diseño. Las relaciones entre tablas se realizan mediante `appid` y `fecha_captura`, respetando la estructura del modelo.

Un mismo juego puede aparecer en varios géneros, categorías o idiomas. Por ello, los resultados de estos grupos no deben sumarse como si fueran categorías excluyentes.

El análisis presenta algunas limitaciones: las reseñas no representan las ventas ni los beneficios; los juegos recientes han tenido menos tiempo para acumular valoraciones; el precio corresponde a la captura y no necesariamente al lanzamiento; y las asociaciones observadas no demuestran causalidad.

En conjunto, Indie, Adventure y RPG presentan medianas de recepción elevadas, aunque Indie también tiene una competencia considerable. Los resultados sirven como orientación para identificar oportunidades de desarrollo, pero no constituyen una garantía de éxito comercial.

<br><br>

## 4. Interpretar y presentar una medida (Tarea 4.4)

### 4.1. Selección de la medida

Se selecciona la mediana de la puntuación de Wilson de los juegos del género Indie, recuperando la Pregunta 1 de la Tarea 4.3.

El resultado obtenido es **70,21 puntos sobre 100**. Esta medida permite evaluar la recepción de los juegos Indie a partir de sus reseñas y es útil para comparar géneros dentro del objetivo del proyecto.

### 4.2. Definición de la medida

La puntuación de Wilson representa el límite inferior del intervalo de confianza del porcentaje de reseñas positivas, con un nivel de confianza del 95 %. Se utiliza en lugar del porcentaje positivo simple porque tiene en cuenta el número total de reseñas: una puntuación basada en muchas valoraciones ofrece más información que otra basada en muy pocas.

Para cada juego se calcula el total de reseñas:

\[
n = R_p + R_n
\]

\[
p = \frac{R_p}{n}
\]

Donde:

- \(R_p\): número de reseñas positivas.
- \(R_n\): número de reseñas negativas.
- \(n\): total de reseñas.
- \(p\): proporción de reseñas positivas.
- \(z = 1,96\): valor correspondiente al nivel de confianza del 95 %.

La puntuación de Wilson se calcula mediante:

\[
W = 100 \cdot
\frac{
p+\frac{z^2}{2n}
-z\sqrt{\frac{p(1-p)}{n}+\frac{z^2}{4n^2}}
}{
1+\frac{z^2}{n}
}
\]

La medida seleccionada es la mediana de las puntuaciones de Wilson individuales de los juegos Indie:

\[
M = \operatorname{Mediana}(W_1,W_2,\ldots,W_k)
\]

**Tipo de medida:** métrica, no KPI. No se ha establecido un objetivo cuantitativo de éxito para un estudio ni una referencia externa que permita evaluar el cumplimiento de dicho objetivo. Por ello, se utiliza como indicador descriptivo de recepción de los usuarios.

**Registros utilizados:**

- Fuente: tabla `juegos` relacionada con `generos`.
- Captura: 18/11/2026.
- Periodo de lanzamiento: 2020-2025, definido durante la preparación de los datos.
- Género: Indie.
- Número mínimo de reseñas: 10.
- Juegos Indie con al menos 10 reseñas: 36.591.

Se incluyen los juegos Indie que cumplen el mínimo de reseñas. Los juegos con menos de 10 reseñas no participan en el cálculo de la mediana, aunque sí cuentan en el análisis de competencia de la Pregunta 1.

Se excluyen los juegos que no pertenecen al género Indie, los juegos apartados durante la preparación y aquellos que no alcanzan el mínimo de reseñas. Si un juego tiene menos de 10 reseñas, su puntuación se considera insuficiente para esta medida y no se calcula.

### 4.3. Comprobación e interpretación

El resultado obtenido mediante SQL es una mediana de Wilson de **70,21 puntos** para el género Indie.

Para validar el resultado se ha realizado un cálculo independiente utilizando los CSV preparados `juegos.csv` y `generos.csv`, sin utilizar el resultado exportado de la consulta SQL como entrada.

El procedimiento consiste en:

1. Relacionar ambos archivos mediante `appid` y `fecha_captura`.
2. Seleccionar los registros del género Indie de la captura del 18/11/2026.
3. Calcular el total de reseñas de cada juego.
4. Excluir los juegos con menos de 10 reseñas.
5. Calcular la puntuación de Wilson individual mediante la fórmula definida.
6. Obtener la mediana de las puntuaciones calculadas.

El cálculo independiente obtiene una mediana de 70,2144 puntos, que redondeada a dos decimales es 70,21. Por tanto, coincide con el resultado de PostgreSQL.

**Interpretación:**

Una mediana de 70,21 indica que la recepción de los juegos Indie típicos de la muestra es relativamente favorable según la puntuación de Wilson. Al utilizar la mediana, el resultado no queda tan condicionado por unos pocos juegos con un número extraordinariamente alto de reseñas.

Este resultado, junto con los 57.977 juegos Indie totales identificados en la consulta, permite observar que el género presenta una recepción favorable, pero también una competencia elevada.

**Limitaciones:**

- Las reseñas representan la opinión de los usuarios que valoran los juegos, no de todos sus compradores.
- La puntuación no mide ventas, ingresos ni rentabilidad.
- Los juegos lanzados recientemente pueden tener menos reseñas acumuladas.
- El mínimo de 10 reseñas reduce la influencia de muestras pequeñas, pero no elimina toda la incertidumbre.
- La mediana resume la distribución y no representa el resultado de todos los juegos.
- El análisis es descriptivo y no demuestra que pertenecer al género Indie provoque una mejor recepción.

Por tanto, el resultado demuestra que la mediana de Wilson de los juegos Indie incluidos es 70,21 puntos. No demuestra que un nuevo juego Indie vaya a obtener esa puntuación ni que sea el género más rentable.

### 4.4. Guardar y reproducir el resultado

La consulta utilizada para calcular la mediana de Wilson de Indie se conserva en `sql/5_indicadores.sql`. Al ejecutarla, guarda el resultado en `reports/mediana_wilson_indie.csv`.

Para reproducir el resultado, desde la raíz del proyecto:

1. Conectar a PostgreSQL utilizando la base de datos `catalogo_steam`.
2. Cargar los datos preparados con `\i sql/2_cargar.sql`, si no están cargados.
3. Ejecutar `\i sql/5_indicadores.sql`.
4. Abrir `reports/mediana_wilson_indie.csv` y comparar su fila con el resultado documentado: `2026-11-18`, `Indie`, 36.591 juegos y 70,21 puntos.

**Prueba de una nueva carga.** Para comprobar que repetir la carga no introduce duplicados, se ejecutan de nuevo `\i sql/2_cargar.sql`, `\i sql/3_comprobar_carga.sql` y `\i sql/5_indicadores.sql`. La carga sustituye las filas de la captura antes de volver a importarlas, así que los recuentos y el resultado deben ser los mismos.

| Comprobación tras la segunda carga | Esperado | Obtenido |
|---|---|---|
| Filas de `juegos` | 81.079 | Pendiente de ejecutar |
| Filas de `generos` | 236.231 | Pendiente de ejecutar |
| Filas de `categorias` | 392.094 | Pendiente de ejecutar |
| Filas de `etiquetas` | 1.344.486 | Pendiente de ejecutar |
| Filas de `idiomas` | 333.369 | Pendiente de ejecutar |
| Filas de `excluidos` | 203 | Pendiente de ejecutar |
| Juegos Indie con 10 o más reseñas | 36.591 | Pendiente de ejecutar |
| Mediana de Wilson de Indie | 70,21 | Pendiente de ejecutar |