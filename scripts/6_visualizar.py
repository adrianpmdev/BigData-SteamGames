"""
Dibuja la mediana de la puntuación de Wilson de cada género (pregunta 1) y comprueba
que el valor de Indie coincide con el indicador de la Tarea 4.4.

Archivos generados
------------------
    reports/graficos/generos_mediana_wilson.png

Uso
---
    python scripts/6_visualizar.py

@author adrianpmdev
"""
from __future__ import annotations

import sys
from pathlib import Path

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
import pandas as pd

# datos.py está en la raíz del proyecto.
sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
from datos import DIR_REPORTS, leer_reporte


# =========================================================================== #
# VARIABLES Y CONSTANTES                                                      #
# =========================================================================== #

SALIDA = DIR_REPORTS / "graficos" / "generos_mediana_wilson.png"
GENERO_INDICADOR = "Indie"
TAMANO_FIGURA = (9, 6)
RESOLUCION_DPI = 150


# =========================================================================== #
# FUNCIONES                                                                   #
# =========================================================================== #

def comprobar_indicador(generos: pd.DataFrame, indicador: pd.DataFrame) -> None:
    """
    Comprueba que la mediana de Indie es la misma en la pregunta 1 y en el indicador.

    Parámetros
    ----------
    generos   : resultado de la pregunta 1.
    indicador : resultado de la Tarea 4.4.

    Lanza
    -----
    ValueError : si no coinciden.
    """
    en_grafico = generos.loc[generos["genero"].eq(GENERO_INDICADOR), "mediana_puntuacion"].tolist()
    esperado = indicador["mediana_wilson"].tolist()
    if en_grafico != esperado:
        raise ValueError(f"La mediana de {GENERO_INDICADOR} no coincide: {en_grafico} frente a {esperado}.")


def dibujar(generos: pd.DataFrame) -> None:
    """
    Guarda un gráfico de barras horizontales con la mediana de cada género.

    Parámetros
    ----------
    generos : resultado de la pregunta 1.
    """
    ordenados = generos.sort_values("mediana_puntuacion")
    figura, ejes = plt.subplots(figsize=TAMANO_FIGURA, layout="constrained")
    barras = ejes.barh(ordenados["genero"], ordenados["mediana_puntuacion"])
    ejes.bar_label(barras, labels=[f"{valor:.2f}".replace(".", ",") for valor in ordenados["mediana_puntuacion"]], padding=3)
    ejes.set(title="Valoración típica por género (juegos de Steam 2020–2025)", xlabel="Mediana de la puntuación de Wilson (0-100)", ylabel="Género", xlim=(0, 100))
    SALIDA.parent.mkdir(parents=True, exist_ok=True)
    figura.savefig(SALIDA, dpi=RESOLUCION_DPI)
    plt.close(figura)


# =========================================================================== #
# MAIN                                                                        #
# =========================================================================== #

def main() -> None:
    """Lee los resultados, los comprueba y guarda el gráfico."""
    # Lectura y comprobación frente al indicador.
    try:
        generos = leer_reporte("generos")
        comprobar_indicador(generos, leer_reporte("indicador"))
    except (OSError, ValueError) as error:
        raise SystemExit(f"No se puede dibujar el gráfico: {error}") from error

    # Gráfico.
    dibujar(generos)
    print(f"Gráfico guardado en {SALIDA}")


if __name__ == "__main__":
    main()
