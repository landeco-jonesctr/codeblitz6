# codeblitz6.R -----------------------------------------------------------------
# Starter script: paths and constants for everyone. Copy the SET UP block to the top of your own script.

# ---- SET UP: paths and constants ----------------------------------------------------------
# GOOD PRACTICE: set every path and "magic number" here, once, at the top of the script.
# If a folder moves or a setting changes, you edit one line instead of hunting through 200.
# (Refer to these variables in your code, never to a typed-out path.)

R_DRIVE    <- "R:/landscape_ecology/codeblitz"
LTM_CSV    <- file.path(R_DRIVE, "codeblitz2/ltm-data.csv")      # tree-level field data
CENTER_CSV <- file.path(R_DRIVE, "codeblitz2/canopy-data.csv")   # plot centers
LIDAR_DIR  <- file.path(R_DRIVE, "codeblitz4")                   # yearly lidar metric rasters
SHARE_DIR  <- file.path(R_DRIVE, "codeblitz6")                   # shared output folder

PLOT_AREA_HA  <- 0.10                        # LTM subplot 1 (18 m diameter)
PLOT_RADIUS_M <- 18
MIN_DBH_CM    <- 10                          # LTM tallies trees >= 10 cm DBH
CRS_UTM       <- "EPSG:26916"                # NAD83 / UTM 16N

library(dplyr)
library(readr)
library(sf)
library(terra)
