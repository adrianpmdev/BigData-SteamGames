"""
Lee los resultados exportados en reports/ y comprueba que se pueden representar.
Lo usan scripts/6_visualizar.py y app.py.

Controles
---------
1. El archivo tiene las columnas esperadas.
2. No está vacío.
3. No hay valores nulos.
4. No hay filas con la clave repetida.

@author adrianpmdev
"""
from __future__ import annotations

from pathlib import Path

import pandas as pd


# =========================================================================== #
# VARIABLES Y CONSTANTES                                                      #
# =========================================================================== #

DIR_REPORTS = Path(__file__).resolve().parent / "reports"
ANIOS = range(2020, 2026)

# Nombre del reporte -> (archivo, clave, resto de columnas).
REPORTES = {
    "generos": ("pregunta_1_generos.csv", ["genero"], ["juegos_totales", "juegos_con_10_resenas", "percentil_25", "mediana_puntuacion", "percentil_75"]),
    "lanzamientos": ("pregunta_2_lanzamientos.csv", ["genero"], [f"lanzamientos_{anio}" for anio in ANIOS]),
    "precio": ("pregunta_3_precio.csv", ["genero", "rango_precio"], ["juegos_totales", "juegos_con_10_resenas", "mediana_puntuacion"]),
    "caracteristicas": ("pregunta_4a_caracteristicas.csv", ["caracteristica", "grupo"], ["juegos_totales", "juegos_con_10_resenas", "mediana_puntuacion"]),
    "idiomas": ("pregunta_4b_idiomas.csv", ["idioma"], ["juegos_totales", "juegos_con_10_resenas", "juegos_con_doblaje", "mediana_puntuacion"]),
    "indicador": ("mediana_wilson_indie.csv", ["fecha_captura", "genero"], ["juegos_con_10_resenas", "mediana_wilson"]),
}


# =========================================================================== #
# FUNCIONES                                                                   #
# =========================================================================== #

def leer_reporte(nombre: str) -> pd.DataFrame:
    """
    Lee un resultado exportado y aplica los controles.

    Parámetros
    ----------
    nombre : clave del reporte en REPORTES.

    Devuelve
    --------
    Datos del reporte.

    Lanza
    -----
    OSError    : si no se puede abrir el archivo.
    ValueError : si el contenido no supera algún control.
    """
    archivo, clave, columnas = REPORTES[nombre]
    datos = pd.read_csv(DIR_REPORTS / archivo, encoding="utf-8-sig")
    faltan = [columna for columna in clave + columnas if columna not in datos.columns]
    if faltan:
        raise ValueError(f"A {archivo} le faltan columnas: {', '.join(faltan)}.")
    if datos.empty:
        raise ValueError(f"{archivo} no tiene filas.")
    if datos[clave + columnas].isna().any().any():
        raise ValueError(f"{archivo} tiene valores vacíos.")
    if datos.duplicated(clave).any():
        raise ValueError(f"{archivo} tiene filas repetidas.")

    return datos
