#Setting up
R_DRIVE    <- "R:/landscape_ecology/codeblitz"
LTM_CSV    <- file.path(R_DRIVE, "codeblitz2/ltm-data.csv")      # tree-level field data
CENTER_CSV <- file.path(R_DRIVE, "codeblitz2/canopy-data.csv")   # plot centers
LIDAR_DIR  <- file.path(R_DRIVE, "codeblitz4")                   # yearly lidar metric rasters
SHARE_DIR  <- file.path(R_DRIVE, "codeblitz6")                   # shared output folder

PLOT_AREA_HA  <- 0.10                        # LTM plot: 0.10 ha circle
PLOT_RADIUS_M <- 17.84
MIN_DBH_CM    <- 10                          # LTM tallies trees >= 10 cm DBH
CRS_UTM       <- "EPSG:26916"                # NAD83 / UTM 16N

library(dplyr)
library(readr)
library(sf)
library(terra)
library(lubridate)
library(sf)

#Organizing data frame
trees<- read.csv(LTM_CSV)
years<- c(2016, 2021, 2023, 2024)
trees<- trees %>%
  filter(year== years) %>%
  rename("plot_id" ="plotId")

canopydata <- read.csv(CENTER_CSV)
canopydata <- canopydata %>%
  rename("plot_id" ="plotId") %>%
  mutate(year = year(mdy(plotDate))) %>%
  filter(year %in% years)

#BA Calculation
ba_machine <- function(dbh){
  ba_tree <- (dbh / 200)^2 * pi #BA of each tree (m2)
  ba_no_na <- as.vector(na.omit(ba_tree)) # BA of each tree, removing NAs
  #ba_tree <- ba_no_na / 0.10 #0.1 ha LTM plot size #ba needs to be per plot not per tree
  ba_plot <- sum(ba_no_na) / 0.10 #0.10 ha LTM plots; BA for entire plot
  return(ba_plot) # m2/ha
}
plots_ba <- trees %>% #did a sanity check on this output and it works
  group_by(plot_id, year) %>%
  summarise(ba = ba_machine(dbh)) %>%
  arrange(plot_id, year)

#TPH Calculation
plots_tph <- trees %>%
    group_by(plot_id, year) %>%
    summarise(tph = n()/PLOT_AREA_HA) %>%
  arrange(plot_id, year)

#QMD Calculation
plots_qmd <- trees %>% #insert function where plots_qmd is just the plot_id, year, and value per plot
  group_by(plot_id, year) %>%
  summarise(qmd <- sqrt(mean(dbh^2))) %>%
  arrange(plot_id, year) %>%
  rename("qmd" = "qmd <- sqrt(mean(dbh^2))")

#CC Calculation
plots_cc <- canopydata %>%
  rename ("cc" = "canopy")

#Constructing Final Data Frame
canopydata <- canopydata %>%
  select(plot_id, year, utmX, utmY) %>%
  group_by(plot_id, year)

trees_all_attributes <- plots_ba %>%
  left_join(plots_tph) %>%
  left_join(plots_qmd) %>%
  left_join(plots_cc) %>%
  distinct() %>%
  select(plot_id, year, ba, tph, qmd, cc, utmX, utmY) %>%
  mutate(utmX = as.numeric(utmX)) %>%
  mutate(utmY = as.numeric(utmY))
trees_all_attributes

#export as shape file
trees_all_attributes <- st_as_sf(trees_all_attributes, coords = c("utmX", "utmY"), crs = st_crs(26916))
st_write(trees_all_attributes, "R:/landscape_ecology/codeblitz/codeblitz6/ltm_plot_metrics.shp")

