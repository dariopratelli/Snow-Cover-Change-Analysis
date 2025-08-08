# Load required libraries
library(terra)     # For raster and vector spatial data handling
library(sf)        # For working with spatial vector formats (shapefiles)
library(ggplot2)   # For creating plots and charts

# ========================
# CUSTOM FUNCTIONS
# ========================

# Calculate the Normalized Difference Snow Index (NDSI)
calcula_ndsi <- function(vis, swir) {
  (vis - swir) / (vis + swir)
}

# Calculate the percentage of snow cover in a binary raster (1 = snow, 0 = no snow)
calcola_perc_neve <- function(raster_bin) {
  neve_pix <- global(raster_bin, "sum", na.rm = TRUE)[[1]]            # Count snow pixels
  tot_pix <- global(!is.na(raster_bin), "sum")[[1]]                   # Count total valid pixels
  (neve_pix / tot_pix) * 100                                          # Percentage snow cover
}

# ========================
# DATA LOADING
# ========================

# Relative paths for portability (GitHub-friendly)
b2_2009 <- rast("./data/rasters/2009/ritaglioB2.tif")  # Visible band (B2) - 2009
b5_2009 <- rast("./data/rasters/2009/ritaglioB5.tif")  # SWIR band (B5) - 2009

b3_2017 <- rast("./data/rasters/2017/ritaglioB3.tif")  # Visible band (B3) - 2017
b6_2017 <- rast("./data/rasters/2017/ritaglioB6.tif")  # SWIR band (B6) - 2017

# Shapefile of lakes (to exclude water from analysis)
laghi <- vect("./data/shapefiles/Laghi_VDA/Laghi_uniti.shp")

# ========================
# NDSI CALCULATION
# ========================

ndsi_2009 <- calcula_ndsi(b2_2009, b5_2009)  # NDSI for 2009
ndsi_2017 <- calcula_ndsi(b3_2017, b6_2017)  # NDSI for 2017

# ========================
# SNOW THRESHOLDING
# ========================

# Empirical threshold: NDSI > 0.35 indicates snow presence
neve_2009 <- ndsi_2009 > 0.35
neve_2017 <- ndsi_2017 > 0.35

# ========================
# MASKING LAKES
# ========================

# Project lakes to match raster CRS
laghi <- project(laghi, crs(neve_2009))

# Mask out lakes from snow rasters
neve_2009_masked <- mask(neve_2009, laghi, inverse = TRUE)
neve_2017_masked <- mask(neve_2017, laghi, inverse = TRUE)

# ========================
# PLOT MASKED SNOW COVER
# ========================

par(mfrow=c(1,2))  # Two plots side by side
plot(neve_2009_masked, main = "Snow 2009 (masked)")
plot(neve_2017_masked, main = "Snow 2017 (masked)")

# ========================
# CALCULATE SNOW PERCENTAGES
# ========================

perc_2009 <- calcola_perc_neve(neve_2009_masked)
perc_2017 <- calcola_perc_neve(neve_2017_masked)
differenza <- perc_2017 - perc_2009

# Print results
cat("Snow cover 2009:", round(perc_2009, 2), "%\n")
cat("Snow cover 2017:", round(perc_2017, 2), "%\n")
cat("Difference (2017 - 2009):", round(differenza, 2), "%\n")

# ========================
# BAR CHART COMPARISON
# ========================

df_neve <- data.frame(
  Year = c("2009", "2017"),
  Percentage = c(perc_2009, perc_2017)
)

grafico_bar <- ggplot(df_neve, aes(x = Year, y = Percentage, fill = Year)) +
  geom_bar(stat = "identity", width = 0.5) +
  geom_text(aes(label = paste0(round(Percentage, 2), "%")), vjust = -0.5) +
  scale_fill_manual(values = c("skyblue", "steelblue")) +
  ylim(0, max(df_neve$Percentage) * 1.2) +
  labs(
    title = "Snow Cover Comparison - Dora Baltea",
    y = "Snow Cover (%)",
    x = "Year"
  ) +
  theme_minimal()

print(grafico_bar)
dev.off()

# ========================
# SNOW LOSS MAP
# ========================

# Identify snow pixels present in 2009 but absent in 2017
perdita_neve <- (neve_2009_masked == 1) & (neve_2017_masked == 0)

# Create visualization map:
# 0 = background, 1 = snow 2009, 2 = snow loss

mappa_visiva <- classify(neve_2009_masked, cbind(NA, 0))  # Set NA to 0
values(mappa_visiva) <- ifelse(values(perdita_neve) == 1, 2, values(mappa_visiva))  # Assign 2 for loss

# Color palette:
# 0 = white (background), 1 = green (snow 2009), 2 = red (loss)
col_palette <- c("white", "green", "red")

plot(mappa_visiva, col = col_palette, legend = FALSE,
     main = "Snow 2009 (green) & loss by 2017 (red)")
