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

trees<- read.csv(LTM_CSV)
canopydata<- read.csv(CENTER_CSV)
years<- c(2016, 2021, 2023, 2024)
trees<- trees %>%
  filter(year== years)


ba_machine <- function(dbh){
  ba_tree <- (dbh / 200)^2 * pi #BA of each tree (m2)
  ba_no_na <- as.vector(na.omit(ba_tree)) # BA of each tree, removing NAs
  ba_tree <- ba_no_na / 0.10 #0.1 ha LTM plot size
  #ba_plot <- sum(ba_no_na) / 0.10 #0.10 ha LTM plots; BA for entire plot
  return(ba_tree) # m2/ha
}
ba <- ba_machine(dbh)

plots_tph<- trees %>%
  group_by(plotId, year) %>%
  summarise(tph= n()*PLOT_AREA_HA)


ltm_data <- ltm_data %>% mutate(ba = ba_machine(dbh)) #adding tree BA to dataset
plot_ba_by_yr <- ltm_data %>% group_by(year) %>% summarize(tot_ba = sum(ba)) #total BA by year


tree_ba<- trees %>%
  mutate(ba = ba_machine(dbh))
plots_ba<- tree_ba %>% group_by(plotId, year) %>% summarize(tot_ba = sum(ba))

#group by year/plot
# get count
