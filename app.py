"""
Dashboard de los resultados del análisis de juegos de Steam (2020-2025).

Cada pestaña responde a una pregunta y tiene un filtro que cambia a la vez las
medidas, el gráfico y la tabla. Lee los CSV de reports/.

Uso
---
    python -m streamlit run app.py

@author adrianpmdev
"""
from __future__ import annotations

import pandas as pd
import streamlit as st

from datos import ANIOS, leer_reporte


# =========================================================================== #
# VARIABLES Y CONSTANTES                                                      #
# =========================================================================== #

MIN_JUEGOS_FIABLE = 30      # con menos juegos valorados, la mediana no es fiable
IDIOMAS_INICIALES = 10
ETIQUETA_PUNTUACION = "Mediana de Wilson (0-100)"
NOMBRES_COLUMNAS = {
    "genero": "Género",
    "rango_precio": "Rango de precio",
    "caracteristica": "Característica",
    "grupo": "Grupo",
    "idioma": "Idioma",
    "juegos_totales": "Juegos",
    "juegos_con_10_resenas": "Con 10+ reseñas",
    "juegos_con_doblaje": "Con doblaje",
    "percentil_25": "Percentil 25",
    "mediana_puntuacion": "Mediana",
    "percentil_75": "Percentil 75",
} | {f"lanzamientos_{anio}": str(anio) for anio in ANIOS}


# =========================================================================== #
# FUNCIONES                                                                   #
# =========================================================================== #

# --------------------------------------------------------------------------- #
# Formato y elementos comunes                                                 #
# --------------------------------------------------------------------------- #

def formatear_numero(numero: float, decimales: int = 0) -> str:
    """
    Formatea un número con punto de miles y coma decimal.

    Parámetros
    ----------
    numero    : valor a formatear.
    decimales : cifras tras la coma.

    Devuelve
    --------
    Número como texto.
    """
    return f"{numero:,.{decimales}f}".translate(str.maketrans(",.", ".,"))


def mostrar_tabla(datos: pd.DataFrame) -> None:
    """
    Muestra una tabla con nombres de columna legibles.

    Parámetros
    ----------
    datos : filas representadas.
    """
    st.dataframe(datos.rename(columns=NOMBRES_COLUMNAS), hide_index=True)


# --------------------------------------------------------------------------- #
# Pestañas                                                                    #
# --------------------------------------------------------------------------- #

def mostrar_generos(datos: pd.DataFrame, indicador: pd.DataFrame) -> None:
    """
    Pregunta 1: valoración y competencia de cada género.

    Parámetros
    ----------
    datos     : resultado de la pregunta 1.
    indicador : resultado de la Tarea 4.4.
    """
    opciones = datos["genero"].tolist()
    elegidos = st.multiselect("Géneros", opciones, default=opciones, key="generos")
    seleccion = datos[datos["genero"].isin(elegidos)]
    if seleccion.empty:
        st.info("Selecciona al menos un género.")

        return

    mejor = seleccion.loc[seleccion["mediana_puntuacion"].idxmax()]
    menor = seleccion.loc[seleccion["juegos_totales"].idxmin()]
    columna_1, columna_2, columna_3 = st.columns(3)
    columna_1.metric(f"Mejor mediana: {mejor['genero']}", f"{formatear_numero(mejor['mediana_puntuacion'], 2)} puntos")
    columna_2.metric(f"Menor competencia: {menor['genero']}", f"{formatear_numero(menor['juegos_totales'])} juegos")
    columna_3.metric("Indicador: mediana Indie", f"{formatear_numero(indicador.iloc[0]['mediana_wilson'], 2)} puntos")

    st.bar_chart(seleccion, x="genero", y="mediana_puntuacion", horizontal=True, sort="-mediana_puntuacion", x_label=ETIQUETA_PUNTUACION, y_label="Género")
    mostrar_tabla(seleccion)
    st.caption("La tarjeta del indicador es fija. Un juego cuenta en todos sus géneros, así que los juegos no se pueden sumar.")


def mostrar_lanzamientos(datos: pd.DataFrame) -> None:
    """
    Pregunta 2: lanzamientos por género y año.

    Parámetros
    ----------
    datos : resultado de la pregunta 2.
    """
    opciones = datos["genero"].tolist()
    elegidos = st.multiselect("Géneros", opciones, default=opciones[:4], key="lanzamientos")
    seleccion = datos[datos["genero"].isin(elegidos)]
    if seleccion.empty:
        st.info("Selecciona al menos un género.")

        return

    primero, ultimo = f"lanzamientos_{ANIOS[0]}", f"lanzamientos_{ANIOS[-1]}"
    crecimiento = seleccion[ultimo] / seleccion[primero]
    mas_nuevo = seleccion.loc[seleccion[ultimo].idxmax()]
    columna_1, columna_2 = st.columns(2)
    columna_1.metric(f"Más lanzamientos en {ANIOS[-1]}: {mas_nuevo['genero']}", f"{formatear_numero(mas_nuevo[ultimo])} juegos")
    columna_2.metric(f"Más crecimiento: {seleccion.loc[crecimiento.idxmax(), 'genero']}", f"× {formatear_numero(crecimiento.max(), 2)}")

    por_anio = seleccion.melt(id_vars="genero", var_name="anio", value_name="lanzamientos")
    por_anio["anio"] = por_anio["anio"].str.removeprefix("lanzamientos_")
    st.line_chart(por_anio, x="anio", y="lanzamientos", color="genero", x_label="Año de lanzamiento", y_label="Juegos lanzados")
    mostrar_tabla(seleccion)


def mostrar_precio(datos: pd.DataFrame) -> None:
    """
    Pregunta 3: valoración por rango de precio dentro de un género.

    Parámetros
    ----------
    datos : resultado de la pregunta 3.
    """
    genero = st.selectbox("Género", sorted(datos["genero"].unique()), key="precio")
    seleccion = datos[datos["genero"].eq(genero)].sort_values("rango_precio")
    fiables = seleccion[seleccion["juegos_con_10_resenas"] >= MIN_JUEGOS_FIABLE]
    columna_1, columna_2 = st.columns(2)
    if fiables.empty:
        columna_1.metric("Mejor rango", "Sin datos suficientes")
    else:
        mejor = fiables.loc[fiables["mediana_puntuacion"].idxmax()]
        columna_1.metric(f"Mejor rango: {mejor['rango_precio'][3:]}", f"{formatear_numero(mejor['mediana_puntuacion'], 2)} puntos")
    columna_2.metric("Rangos con datos", len(seleccion))

    st.bar_chart(seleccion, x="rango_precio", y="mediana_puntuacion", x_label="Rango de precio", y_label=ETIQUETA_PUNTUACION)
    mostrar_tabla(seleccion)
    escasos = seleccion[seleccion["juegos_con_10_resenas"] < MIN_JUEGOS_FIABLE]
    if not escasos.empty:
        st.warning(f"Rangos con menos de {MIN_JUEGOS_FIABLE} juegos valorados, poco fiables: {', '.join(escasos['rango_precio'].str[3:])}.")


def mostrar_caracteristicas(datos: pd.DataFrame) -> None:
    """
    Pregunta 4a: juegos con y sin cada característica de diseño.

    Parámetros
    ----------
    datos : resultado de la pregunta 4a.
    """
    opciones = sorted(datos["caracteristica"].unique())
    elegidas = st.multiselect("Características", opciones, default=opciones, key="caracteristicas")
    seleccion = datos[datos["caracteristica"].isin(elegidas)]
    if seleccion.empty:
        st.info("Selecciona al menos una característica.")

        return

    medianas = seleccion.pivot(index="caracteristica", columns="grupo", values="mediana_puntuacion")
    diferencia = medianas["Con"] - medianas["Sin"]
    columna_1, columna_2 = st.columns(2)
    columna_1.metric(f"Mayor diferencia a favor: {diferencia.idxmax()}", f"{formatear_numero(diferencia.max(), 2)} puntos")
    columna_2.metric(f"Menor diferencia: {diferencia.idxmin()}", f"{formatear_numero(diferencia.min(), 2)} puntos")

    st.bar_chart(seleccion, x="caracteristica", y="mediana_puntuacion", color="grupo", stack=False, horizontal=True, x_label=ETIQUETA_PUNTUACION, y_label="Característica")
    mostrar_tabla(seleccion)
    st.caption("La diferencia es «Con» menos «Sin». Es una asociación, no una causa.")


def mostrar_idiomas(datos: pd.DataFrame) -> None:
    """
    Pregunta 4b: uso y valoración de cada idioma.

    Parámetros
    ----------
    datos : resultado de la pregunta 4b.
    """
    opciones = datos.sort_values("juegos_totales", ascending=False)["idioma"].tolist()
    elegidos = st.multiselect("Idiomas", opciones, default=opciones[:IDIOMAS_INICIALES], key="idiomas")
    seleccion = datos[datos["idioma"].isin(elegidos)]
    if seleccion.empty:
        st.info("Selecciona al menos un idioma.")

        return

    usado = seleccion.loc[seleccion["juegos_totales"].idxmax()]
    mejor = seleccion.loc[seleccion["mediana_puntuacion"].idxmax()]
    columna_1, columna_2 = st.columns(2)
    columna_1.metric(f"Más usado: {usado['idioma']}", f"{formatear_numero(usado['juegos_totales'])} juegos")
    columna_2.metric(f"Mejor mediana: {mejor['idioma']}", f"{formatear_numero(mejor['mediana_puntuacion'], 2)} puntos")

    st.bar_chart(seleccion, x="idioma", y="mediana_puntuacion", horizontal=True, sort="-mediana_puntuacion", x_label=ETIQUETA_PUNTUACION, y_label="Idioma")
    mostrar_tabla(seleccion)


# =========================================================================== #
# MAIN                                                                        #
# =========================================================================== #

def main() -> None:
    """Lee los resultados y monta las pestañas."""
    st.set_page_config(page_title="Juegos de Steam 2020–2025", layout="wide")
    st.title("¿Qué juego debería desarrollar un estudio?")
    st.caption("Juegos de Steam lanzados entre 2020 y 2025, captura del 18/11/2026. Puntuación de Wilson (0-100) con 10 o más reseñas. Las reseñas no son ventas.")

    # Lectura de todos los resultados, con aviso si alguno falla.
    try:
        reportes = {nombre: leer_reporte(nombre) for nombre in ("generos", "indicador", "lanzamientos", "precio", "caracteristicas", "idiomas")}
    except (OSError, ValueError) as error:
        st.error(f"No se pueden leer los datos: {error}")
        st.stop()

    # Una pestaña por pregunta.
    generos, lanzamientos, precio, diseno = st.tabs(["Géneros", "Lanzamientos", "Precio", "Diseño e idiomas"])
    with generos:
        mostrar_generos(reportes["generos"], reportes["indicador"])
    with lanzamientos:
        mostrar_lanzamientos(reportes["lanzamientos"])
    with precio:
        mostrar_precio(reportes["precio"])
    with diseno:
        st.subheader("Características de diseño")
        mostrar_caracteristicas(reportes["caracteristicas"])
        st.subheader("Idiomas")
        mostrar_idiomas(reportes["idiomas"])


if __name__ == "__main__":
    main()
