# Visualización y dashboard

1. [Representar (Tarea 5.1)](#1-representar-tarea-51)
2. [Dashboard (Tarea 5.2)](#2-dashboard-tarea-52)
3. [Filtros (Tarea 5.3)](#3-filtros-tarea-53)
4. [Comprobar y presentar (Tarea 5.4)](#4-comprobar-y-presentar-tarea-54)

<br><br>

## 1. Representar (Tarea 5.1)

Gráfico estático de la medida de la fase anterior. Las fórmulas, resultados y limitaciones están en [3_analisis.md](3_analisis.md).

| Apartado | Información |
|---|---|
| **Resultado representado** | Pregunta 1: mediana de la puntuación de Wilson por género (`reports/pregunta_1_generos.csv`). |
| **Gráfico** | Barras horizontales ordenadas, con el eje desde cero. Cada barra es un género. |
| **Qué muestra** | Indie tiene la mediana más alta (70,21) y Massively Multiplayer la más baja (54,12). |
| **Comprobación** | La mediana de Indie coincide con `reports/mediana_wilson_indie.csv`. El script se detiene si no coincide. |

![Mediana de Wilson por género](../reports/graficos/generos_mediana_wilson.png)

<br><br>

## 2. Dashboard (Tarea 5.2)

Aplicación local en Streamlit que lee los CSV de `reports/`, sin conectar a PostgreSQL.

| Pestaña | Pregunta | Gráfico | Medidas |
|---|---|---|---|
| Géneros | 1 | Barras de la mediana por género | Mejor mediana, menor competencia e indicador de Indie |
| Lanzamientos | 2 | Líneas de lanzamientos por año | Más lanzamientos en 2025 y mayor crecimiento desde 2020 |
| Precio | 3 | Barras de la mediana por rango de precio | Mejor rango y rangos con datos |
| Diseño e idiomas | 4 | Barras con y sin cada característica, y barras por idioma | Diferencias, idioma más usado y mejor mediana |

Cada pestaña incluye la tabla con las filas representadas. El mejor rango de precio solo se elige entre rangos con 30 juegos valorados o más.

### Ejecución

Desde la raíz del proyecto, con el entorno creado por `scripts/0_entorno.py`:

```
.\.venv\Scripts\python.exe scripts/6_visualizar.py
.\.venv\Scripts\python.exe -m streamlit run app.py
```

Las dependencias están en `requirements.txt`. `datos.py` lee y comprueba los CSV para los dos programas. Para mostrar una carga nueva hay que volver a ejecutar `sql/4_consultas.sql` y `sql/5_indicadores.sql` y recargar la página.

<br><br>

## 3. Filtros (Tarea 5.3)

Las opciones de los filtros salen de los CSV. Cada filtro cambia las medidas, el gráfico y la tabla de su bloque. La tarjeta del indicador de Indie es fija.

| Pestaña | Filtro |
|---|---|
| Géneros y Lanzamientos | Varios géneros |
| Precio | Un género |
| Diseño e idiomas | Varias características y varios idiomas |

| Selección | Esperado | Obtenido |
|---|---|---|
| Todos los géneros | 12 filas, mejor mediana Indie 70,21 | Igual |
| Action y Racing | 2 filas, mejor mediana Action 68,51, menor competencia Racing con 2.936 juegos | Igual |
| Ningún género | Aviso, sin medidas, gráfico ni tabla de géneros | Igual |
| Precio de Free To Play | 5 rangos y aviso de rangos poco fiables | Igual |

Los valores coinciden con los CSV exportados.

<br><br>

## 4. Comprobar y presentar (Tarea 5.4)

![Captura del dashboard](../reports/graficos/dashboard.png)

La pantalla muestra el periodo, la fecha de la captura, la unidad de la puntuación y que las reseñas no son ventas. Si falta un CSV o le faltan datos, se muestra un error y la aplicación se detiene.
