<div align="center">

# 🎮 BigData-SteamGames 🎮

### Análisis del catálogo de Steam para orientar decisiones de desarrollo de videojuegos

**Proyecto personal de análisis de datos · 2026**

![Python](https://img.shields.io/badge/Python-3.15-3776AB?style=for-the-badge&logo=python&logoColor=white)
![Pandas](https://img.shields.io/badge/pandas-3.1.1-150458?style=for-the-badge&logo=pandas&logoColor=white)
![Matplotlib](https://img.shields.io/badge/Matplotlib-3.11.2-11557C?style=for-the-badge)
![PyArrow](https://img.shields.io/badge/PyArrow-26.0.1-000000?style=for-the-badge&logo=apachearrow&logoColor=white)
![Streamlit](https://img.shields.io/badge/Streamlit-1.67.0-FF4B4B?style=for-the-badge&logo=streamlit&logoColor=white)

[![Author](https://img.shields.io/badge/Author-adrianpmdev-181717?style=for-the-badge&logo=github&logoColor=white)](https://github.com/adrianpmdev)

[Descripción](#-descripción) · [Propósito](#-propósito) · [Características](#-características) · [Preguntas de análisis](#-preguntas-de-análisis) · [Dataset](#-dataset) · [Tecnologías](#-tecnologías) · [Enfoque](#-enfoque-del-proyecto) · [Estructura](#-estructura-del-repositorio) · [Configuración](#-configuración-y-ejecución) · [Documentación](#-documentación)

</div>

---

<br>

## 📖 Descripción

**BigData-SteamGames** es un proyecto de análisis Big Data sobre el catálogo de videojuegos de Steam, centrado en los juegos vinculados al periodo **2020–2025**.

El proyecto parte de una pregunta orientada al desarrollo de videojuegos: **si un estudio tuviera que elegir qué género y qué categoría desarrollar, ¿qué oportunidades podría identificar analizando el mercado de Steam?**

Para responderla, se construye un dataset propio a partir de las API de Steam y se desarrolla un proceso de recopilación, preparación, modelado y análisis de los datos.

Se estudian características como los géneros, las categorías, las etiquetas de la comunidad, los precios, las reseñas y los idiomas para identificar tendencias y relaciones que puedan ayudar a orientar decisiones de desarrollo.

---

<br>

## 🎯 Propósito

El objetivo es **utilizar datos reales del catálogo de Steam para identificar géneros y características de videojuegos con una recepción favorable y estudiar el nivel de competencia existente**.

El proyecto busca transformar la información de la tienda en indicadores comparables que permitan analizar:

- 🎮 **Oferta:** qué géneros concentran más lanzamientos y competencia.
- ⭐ **Recepción:** qué géneros obtienen mejores valoraciones de los usuarios.
- 💰 **Precio:** qué rangos de precio presentan una mejor recepción.
- 🕹️ **Diseño:** qué características de los juegos se asocian con mejores valoraciones.
- 🌍 **Idiomas:** qué idiomas tienen mayor presencia y cómo se relacionan con la recepción.

Los resultados sirven como orientación para estudiar oportunidades de desarrollo, no como una predicción de ventas o rentabilidad.

---

<br>

## 🚀 Características

- 📥 **Recopilación propia:** obtención de información directamente desde las API de Steam.
- 🗂️ **Dataset semiestructurado:** almacenamiento de los datos originales en archivos JSONL.
- 🧹 **Preparación de datos:** diagnóstico, limpieza, transformación y normalización de los registros.
- 📦 **Almacenamiento eficiente:** generación de tablas preparadas en formato Parquet.
- 🗄️ **Modelado relacional:** organización de los datos en PostgreSQL mediante claves primarias y foráneas.
- 🔎 **Análisis SQL:** consultas para estudiar la oferta, la recepción, los precios y las características de los videojuegos.
- 📊 **Métricas y visualización:** utilización de la puntuación de Wilson y presentación de resultados.

---

<br>

## 🔎 Preguntas de análisis

El proyecto se organiza en torno a cinco preguntas principales:

1. **Éxito y competencia:** ¿qué géneros tienen mejor relación entre recepción de los usuarios y competencia?
2. **Evolución del mercado:** ¿cómo ha evolucionado el número de lanzamientos de cada género entre 2020 y 2025?
3. **Precio:** ¿qué rango de precio tiene mejor recepción en cada género?
4. **Características de diseño:** ¿qué características (un jugador, multijugador, cooperativo, competitivo, realidad virtual y contenido de la comunidad) se asocian con una mayor recepción?
5. **Idiomas:** ¿qué idiomas son los más utilizados y cuáles se asocian con mejores valoraciones?

Para medir la recepción se utiliza la **puntuación de Wilson**, considerando un mínimo de 10 reseñas para los cálculos correspondientes. Esta medida permite tener en cuenta el tamaño de la muestra de valoraciones y no depender únicamente del porcentaje positivo.

---

<br>

## 🗂️ Dataset

El dataset se ha construido mediante una captura propia de información de la tienda Steam.

| Apartado | Información |
|---|---|
| **Fuente** | API de Steam y API de la tienda |
| **Cobertura** | Catálogo global de Steam |
| **Periodo estudiado** | 01/01/2020 – 31/12/2025 |
| **Captura** | 18/11/2026 – 24/11/2026 |
| **Juegos en el catálogo** | 201.397 |
| **Registros con ficha original** | 81.282 |
| **Juegos preparados** | 81.079 |
| **Datos originales** | 4 archivos JSONL, aproximadamente 125 MB |
| **Datos preparados** | 6 tablas Parquet, aproximadamente 7,8 MB |
| **Precios** | Tienda de Steam de España, en euros |

Se incluyen juegos que tienen alguna de sus fechas relevantes dentro del periodo: fecha de la tienda, fecha de lanzamiento en Steam, fecha original o fecha de salida del acceso anticipado.

Los datos contienen información sobre:

- Géneros oficiales y categorías de Steam.
- Etiquetas asignadas por la comunidad.
- Reseñas positivas y negativas.
- Precios, descuentos y juegos gratuitos.
- Fechas de lanzamiento.
- Idiomas disponibles y doblaje.

**Limitaciones del dataset:**

- Las reseñas representan la opinión de los usuarios que valoran los juegos, no las ventas reales.
- Los juegos más recientes han tenido menos tiempo para acumular reseñas.
- Los precios corresponden a la captura en la tienda española, no al precio de lanzamiento.
- Las relaciones observadas son descriptivas y no demuestran causalidad.

La recopilación utiliza la [Steam Web API](https://partner.steamgames.com/doc/webapi), cuyos datos están sujetos a sus [condiciones de uso](https://steamcommunity.com/dev/apiterms).

---

<br>

## 🛠️ Tecnologías

| Área | Tecnología | Uso |
|---|---|---|
| **Lenguaje** | ![Python](https://img.shields.io/badge/Python-3.15-3776AB?style=flat-square&logo=python&logoColor=white) | Desarrollo de scripts de recopilación y preparación. |
| **Manipulación de datos** | ![Pandas](https://img.shields.io/badge/pandas-3.1.1-150458?style=flat-square&logo=pandas&logoColor=white) | Lectura, limpieza, transformación y análisis de datos. |
| **Visualización** | ![Matplotlib](https://img.shields.io/badge/Matplotlib-3.11.2-11557C?style=flat-square) | Generación de gráficos. |
| **Formato columnar** | ![PyArrow](https://img.shields.io/badge/PyArrow-26.0.1-000000?style=flat-square&logo=apachearrow&logoColor=white) | Lectura y escritura de archivos Parquet. |
| **Presentación** | ![Streamlit](https://img.shields.io/badge/Streamlit-1.67.0-FF4B4B?style=flat-square&logo=streamlit&logoColor=white) | Herramientas de presentación de resultados. |
| **Base de datos** | PostgreSQL | Modelado relacional y almacenamiento de las tablas. |
| **Consultas** | SQL | Carga, consulta y análisis de los datos. |
| **Datos originales** | JSONL | Almacenamiento de la captura de Steam. |
| **Datos preparados** | Parquet | Almacenamiento de las tablas transformadas. |

---

<br>

## 🏗️ Enfoque del proyecto

El proyecto sigue un flujo de trabajo de datos dividido en tres fases principales:

```mermaid
flowchart LR
    A["API de Steam"] --> B["Recopilación"]
    B --> C["Archivos JSONL"]
    C --> D["Diagnóstico y preparación"]
    D --> E["Validación"]
    E --> F["Tablas Parquet"]
    F --> G["Modelado en PostgreSQL"]
    G --> H["Consultas SQL"]
    H --> I["Indicadores y resultados"]
```

- 📥 **Recopilación:** descarga de los datos desde las API y almacenamiento de los registros originales.
- 🧹 **Preparación:** diagnóstico, limpieza, separación de atributos multivalor y generación de tablas.
- 🗄️ **Modelado y análisis:** carga en PostgreSQL, definición del esquema relacional y ejecución de consultas SQL.

Cada fase cuenta con su propia documentación para facilitar la comprensión y reproducción del proceso.

---

<br>

## 📁 Estructura del repositorio

```text
BigData-SteamGames/
│
├── data/
│   ├── raw/                  # Capturas originales en JSONL
│   └── processed/            # Tablas preparadas en Parquet
│
├── docs/
│   ├── 1_recopilacion.md
│   ├── 2_preparacion.md
│   ├── 3_analisis.md
│   └── Tablas.jpg
│
├── reports/
│   ├── mediana_wilson_indie.csv
│   ├── pregunta_1_generos.csv
│   ├── pregunta_2_lanzamientos.csv
│   ├── pregunta_3_precio.csv
│   ├── pregunta_4a_caracteristicas.csv
│   └── pregunta_4b_idiomas.csv
│
├── scripts/
│   ├── 0_entorno.py
│   ├── 1_ingesta.py
│   ├── 2_diagnostico.py
│   ├── 3_transformacion.py
│   ├── 4_validacion.py
│   └── 5_preparar_carga.py
│
├── sql/
│   ├── 1_esquema.sql
│   ├── 2_cargar.sql
│   ├── 3_comprobar_carga.sql
│   ├── 4_consultas.sql
│   └── 5_indicadores.sql
│
├── .gitignore
├── LICENSE
├── NOTICE
├── README.md
└── requirements.txt
```

---

<br>

## ⚙️ Configuración y ejecución

### Requisitos

- Python 3.15.
- PostgreSQL para el modelado y análisis SQL.
- Windows, para el script de creación automática del entorno virtual.

### Crear el entorno

Desde la raíz del repositorio:

```bash
python scripts/0_entorno.py
```

Activar el entorno en PowerShell:

```powershell
.venv\Scripts\Activate.ps1
```

El script crea el entorno virtual `.venv` e instala las dependencias de `requirements.txt`.

### Recopilar los datos

Para realizar una nueva captura:

```bash
python scripts/1_ingesta.py --api-key <STEAM_API_KEY> --fecha AAAA-MM-DD
```

La clave de Steam Web API debe mantenerse privada y no guardarse en el repositorio.

### Preparar los datos

Con una captura disponible en `data/raw/`:

```bash
python scripts/2_diagnostico.py --fecha AAAA-MM-DD

python scripts/3_transformacion.py --fecha AAAA-MM-DD

python scripts/4_validacion.py --fecha AAAA-MM-DD
```

### Cargar y analizar en PostgreSQL

Conectar a la base de datos:

```bash
psql -U postgres -d catalogo_steam
```

Desde `psql`, ejecutar:

```sql
\i sql/1_esquema.sql
\i sql/2_cargar.sql
\i sql/3_comprobar_carga.sql
```

Las consultas de análisis se encuentran en `sql/4_consultas.sql` y `sql/5_indicadores.sql`.

---

<br>

## 📚 Documentación

El repositorio incluye documentación específica de cada fase del proyecto:

| Documento | Descripción |
|---|---|
| [1. Recopilación y organización del dataset](docs/1_recopilacion.md) | Fuente de datos, método de recopilación, archivos originales, estructura y revisión de los datos. |
| [2. Preparación de los datos](docs/2_preparacion.md) | Diagnóstico, decisiones de transformación, limpieza, validaciones y generación de tablas Parquet. |
| [3. Modelado y análisis con SQL](docs/3_analisis.md) | Modelo relacional, carga en PostgreSQL, consultas SQL, interpretación de resultados e indicadores. |

---

<br>

## 📄 Licencia

Código fuente bajo licencia **MIT**. Los datos procedentes de Steam y el contenido de terceros quedan excluidos. Consulta [LICENSE](LICENSE) y [NOTICE](NOTICE) para más información.

---

<br>

## 👤 Autor

[@adrianpmdev](https://github.com/adrianpmdev) · Junior Full Stack Developer

---

<br>

<div align="center">

✨ Hecho en **2026** por [@adrianpmdev](https://github.com/adrianpmdev) ✨

</div>
