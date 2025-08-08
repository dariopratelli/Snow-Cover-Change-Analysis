
# ❄️ Snow Cover Change Analysis in R

Analyze and visualize snow cover changes over time using satellite raster data.  
This script computes the **Normalized Difference Snow Index (NDSI)**, masks water bodies, calculates snow cover percentage, and produces both charts and thematic maps for environmental and climate studies.

## 📂 Repository Structure

/project-root/
│
├── data/
│   ├── rasters/
│   │   ├── 2009/
│   │   │   ├── ritaglioB2.tif
│   │   │   └── ritaglioB5.tif
│   │   └── 2017/
│   │       ├── ritaglioB3.tif
│   │       └── ritaglioB6.tif
│   └── shapefiles/
│       └── Laghi\_VDA/
│           └── Laghi\_uniti.shp
│
└── scripts/
└── snow\_cover\_analysis.R


## ⚙️ Requirements

- **R version** ≥ 4.0
- Packages:
  - [`terra`](https://cran.r-project.org/package=terra)
  - [`sf`](https://cran.r-project.org/package=sf)
  - [`ggplot2`](https://cran.r-project.org/package=ggplot2)

Install them with:
```r
install.packages(c("terra", "sf", "ggplot2"))
```

## 🚀 How to Run

1. Clone this repository:

```bash
git clone https://github.com/username/snow-cover-analysis.git
```

2. Place your raster and shapefile data into the `data/` folder, following the structure above.

3. Open `scripts/snow_cover_analysis.R` in RStudio or run in R:

```r
source("scripts/snow_cover_analysis.R")
```

## 📊 What the Script Does

* **Calculates NDSI** from visible and SWIR bands.
* **Applies a threshold** (default > 0.35) to detect snow.
* **Masks water bodies** using shapefiles.
* **Computes snow cover %** for each year.
* **Generates**:

  * Bar chart comparing years.
  * Map showing snow loss between years.

## 🖼 Example Output

Bar chart:

```
2009:  X% snow cover
2017:  Y% snow cover
Difference: Z%
```
Map:

* Green = Snow in 2009
* Red = Snow lost by 2017
* White = No snow

## 📜 License

This project is licensed under the [MIT License](LICENSE).

## ✨ Author
Developed by \[dariopratelli] — for climate change monitoring and remote sensing studies.



