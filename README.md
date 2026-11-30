# codeblitz6: Putting it all together

Over the last five blitzes you built the pieces. Today we connect them.

| Blitz | What you made | Role in the model | Picture |
|---|---|---|---|
| [codeblitz2](https://github.com/landeco-jonesctr/codeblitz2) | Basal area, density and QMD at long-term monitoring (LTM) plots: **point data** | the **response** we want to predict | <img src="media/cb2_ba_points.png" width="170"> |
| [codeblitz3](https://github.com/landeco-jonesctr/codeblitz3) and [4](https://github.com/landeco-jonesctr/codeblitz4) | `master_metrics()` and `LAScatalog` processing: **rasters** of lidar metrics, one per year | the **features** | <img src="media/cb4_lidar_cover.png" width="170"> |
| [codeblitz5](https://github.com/landeco-jonesctr/codeblitz5) | Random forests, validation and error metrics | the **model** | <img src="media/cb5_observed_vs_predicted.jpg" width="170"> |

*Pictures: BA at LTM plots in 2021 (codeblitz2); a 3 km square of a lidar cover metric, proportion of returns above 2 m (codeblitz4); observed vs. predicted from the codeblitz5 random forest.*

## 🧭 The plan

The lab splits into two teams that work **at the same time**:

- **Team LTM** turns the long-term monitoring field data into a plot-level shapefile.
- **Team ALS** (airborne laser scanning) loads the yearly lidar rasters into a list.

Then we put the halves together by extracting lidar values at each plot. Next time, we'll use that table to fit a random forest and compare predicted to observed.

<p align="center"><img src="media/workflow.png" width="850" alt="Workflow: Team LTM makes a plot shapefile, Team ALS makes a list of yearly rasters, together they extract lidar at plots, then a random forest and a predicted vs observed graph"></p>

The teams don't need each other's work to get started. They only need to agree on **what the hand-off looks like** (column names, what "year" is called). Each team's section describes its hand-off.

## 🎯 Learning objectives

- Turn a tree-level table into a plot-level spatial dataset
- Organize a multi-year raster dataset as a **list**, and check that the years line up
- Extract raster values at plots **using the matching year**
- Share code with teammates using a team branch on GitHub
- Apply the codeblitz5 random forest workflow to real lab data

## 🚀 Getting started

1. **Clone** the repository: in RStudio, *File / New Project / Version Control / Git*, paste `https://github.com/landeco-jonesctr/codeblitz6`. (Need a refresher on cloning and branching? See [codeblitz1](https://github.com/landeco-jonesctr/codeblitz1#instructions-part-1).)
2. **Make a branch with your team's name** so your team can share code: `team-ltm` or `team-als`. One person creates and pushes it. Everyone else pulls it and switches to it.
3. **Commit and push often, and pull often.** Pushing shares your code. Pulling is how you *see your teammates' code*. Think about why: what happens if you push without pulling first, when a teammate has pushed to the same branch?
4. **Open [`codeblitz6.R`](codeblitz6.R)** and run it. It holds the **SET UP** block: every path and constant you'll need.
5. **Make your own script** (`team_ltm.R` or `team_als.R`) and copy the SET UP block to the top.

> **Good practice:** put every file path and fixed number (years, plot size, CRS) in variables at the top of your script, not buried in the middle. If a folder moves or a setting changes, you edit one line.

## 📚 Data and code sources

| What | Location | Notes |
|---|---|---|
| Tree-level field data, 2001-2025 | `R:/landscape_ecology/codeblitz/codeblitz2/ltm-data.csv` | One row per **tree** per year. Columns include `plotId, treeNumber, year, species, dbh, snag, utmX, utmY` |
| Plot center coordinates | `R:/landscape_ecology/codeblitz/codeblitz2/canopy-data.csv` | One row per plot **visit**. Columns: `plotDate, plotId, utmX, utmY, canopy` (canopy cover, %) |
| Yearly lidar metric rasters | `R:/landscape_ecology/codeblitz/codeblitz4/<year>/<year>_metrics.tif` | **2016, 2021, 2023, 2024.** Multi-layer, 20 m cells |
| Code that made the lidar metrics | `Master_metrics_function.R` in [codeblitz4](https://github.com/landeco-jonesctr/codeblitz4) | Layer definitions |
| Random forest code | [codeblitz5](https://github.com/landeco-jonesctr/codeblitz5) README, Steps 2-9 | |
| Shared output folder | `R:/landscape_ecology/codeblitz/codeblitz6/` | Team LTM saves the shapefile here |

Things to watch for:

- `utmX` / `utmY` in `ltm-data.csv` are **tree** locations, not plot centers. Plot centers are in a different file.
- LTM plots are 18 m diameter subplots (about 0.10 ha). Only trees ≥ 10 cm DBH are measured.
- Snags are in the table. Decide whether they belong in a live-tree basal area, and write down what you decided.
- Only keep field years that have a lidar raster.

---

## 🌲 Team LTM: field data

**Goal.** One shapefile with one point per plot per year, carrying BA, density and QMD, for the years we have lidar.

<p align="center"><img src="media/ltm_by_year.png" width="800" alt="Map of LTM plots by year, colored by basal area"></p>
<p align="center"><em>What you're building: the plots in each lidar year, colored by basal area.</em></p>

### Final product

One shapefile, **`ltm_plot_metrics.shp`**, saved to the shared output folder (`R:/landscape_ecology/codeblitz/codeblitz6/`). A shapefile is really several files (`.shp`, `.shx`, `.dbf`, `.prj`). Keep them together.

- **One point per plot per year**, at the plot center, in UTM zone 16N (NAD83).
- **About 750 points.** Roughly 180-196 plots in each of 2016, 2021, 2023 and 2024.
- **These columns.** Team ALS and the random forest steps expect these exact names:

| Column | Meaning | Typical values (sanity check) |
|---|---|---|
| `plot_id` | plot number | |
| `year` | measurement year (numeric) | 2016, 2021, 2023, 2024 |
| `ba` | basal area, m² / ha | most plots 7-19 |
| `tph` | density, trees / ha | most plots 70-240 |
| `qmd` | quadratic mean diameter, cm | most plots 26-41 |
| `cc` | canopy cover, % | most plots 33-87 |
| geometry | plot center | |

`cc` comes from `canopy-data.csv`, which has one canopy cover measurement per plot per year. That file also holds the plot centers.

**What the finished attribute table looks like** (first rows of 2021):

| plot_id | year | ba | tph | qmd | cc | geometry |
|---|---|---|---|---|---|---|
| 325 | 2021 | 10.6 | 110 | 35.0 | 56.3 | POINT (740869 3457141) |
| 326 | 2021 | 24.8 | 190 | 40.8 | 94.0 | POINT (738874 3453706) |
| 327 | 2021 | 9.0 | 230 | 22.3 | 66.5 | POINT (739569 3462115) |
| 328 | 2021 | 20.6 | 240 | 33.1 | 79.2 | POINT (741179 3459250) |
| 329 | 2021 | 14.0 | 40 | 66.8 | 7.7 | POINT (750636 3460086) |

Shapefile column names are cut to 10 characters, so keep them short.

**Functions to try, in roughly this order.** Look up each one, then string them together.

`read_csv()` → `filter()` → `group_by()` → `summarise()` → `left_join()` → `st_as_sf()` → `st_write()`

**Code from earlier blitzes.** In codeblitz2, teams wrote these calculations. Read them before you copy them, and check that they do what you need: [basal area](https://github.com/landeco-jonesctr/codeblitz2/blob/main/ba_machine.R) · [density](https://github.com/landeco-jonesctr/codeblitz2/blob/main/density.R) · [QMD](https://github.com/landeco-jonesctr/codeblitz2/blob/main/qmd.R). For `st_as_sf()`, see the [sf documentation](https://r-spatial.github.io/sf/reference/st_as_sf.html).

> 💡 **Tip:** New to `group_by()` and `summarise()`? The [data transformation chapter of *R for Data Science*](https://r4ds.hadley.nz/data-transform.html) covers them, and the [joins chapter](https://r4ds.hadley.nz/joins.html) covers `left_join()`.

**Check yourself.**

- How many plots per year do you have? Does it match the ranges above?
- Do a plot by hand. Each tree's basal area is π × (DBH in cm ÷ 200)² in m². Add up the trees in one plot and divide by the plot area (0.10 ha). Does your table agree?
- Does every plot have exactly one center in `canopy-data.csv`? How would you check?
- Plot your points for one year on top of one lidar raster layer. Do they land on the property?

> ### ⚠️ Decision for your team: plots that go missing
> Count the distinct plot-year combinations in the **raw** data for these four years, and compare to the rows in your table. A few plot-years will be **missing**.
>
> 1. **Find out which ones, and why.**
> 2. **Decide:** drop them, or keep them with **BA = 0** (and `tph = 0`)?
> 3. **Discuss it as a team, write down your decision and your reasoning, and tell Jeff.** It changes what the model sees.

> ### 📌 PUSH
> Team LTM is done. **Commit and push your script to the `team-ltm` branch** (Git tab → Commit → Push). The shapefile itself lives in the shared folder on the R: drive. The *code that made it* goes to GitHub.

---

## 🛰️ Team ALS: lidar rasters

**Goal.** A named **list** of rasters, one per year: `rasters[["2021"]]`. Each element is a multi-layer `SpatRaster` of lidar metrics.

<p align="center"><img src="media/als_by_year.png" width="800" alt="The same lidar cover layer, same 3 km square, in 2016, 2021, 2023 and 2024"></p>
<p align="center"><em>What the list holds: the same layer (proportion of returns above 2 m), the same 3 km square, four years.</em></p>

**Agree on the hand-off first.** The list names are the years, as text (`"2016"`, `"2021"`, ...), so that Team LTM's `year` column can pick the right raster.

**Let R find the files.** Don't type the file names by hand. The year folders all follow one pattern: `<year>/<year>_metrics.tif`. Have R list the folders, keep the ones named like a year, and build the file names from the pattern. `Sys.glob()` lets you use wildcards (`*` matches anything) if you'd rather find the files directly.

**Functions to try, in roughly this order.**

`list.dirs()` (or `list.files()`, `Sys.glob()`) → `grepl()` → `file.path()` → `paste0()` → `file.exists()` → `for` loop → `terra::rast()`

**What are all those layers?** See the [codeblitz3 summary of lidar metrics](https://github.com/landeco-jonesctr/codeblitz3/blob/main/SUPPORT.md) (what each family measures and how it relates to forest structure) and [`Master_metrics_function.R`](https://github.com/landeco-jonesctr/codeblitz4/blob/main/Master_metrics_function.R) from codeblitz4 (the code that made them).

**Building a list with a `for` loop.** Start with an empty list, loop over the years, and store each result in the list under its year.

```r
out <- list()                              # 1. start with an empty list
for (yr in c("2016", "2021", "2023")) {    # 2. one pass per year
  out[[yr]] <- paste("results for", yr)    # 3. store the result in the list, under that year
}
names(out)                                 # "2016" "2021" "2023"
out[["2021"]]                              # get one year's element back by name
```

In your loop, step 3 would be `rast()` on that year's file. Try it with two years first, and use `print(yr)` inside the loop to see which year it's on.

**Check yourself.**

- Does every year have the same number of layers, with identical names? (`nlyr()`, `names()`, `identical()`)
- Do all years share the same resolution and grid? (`res()`, `compareGeom()`)
- Plot one layer from two different years. What changed on the landscape between them?
- **Discuss as a team, then tell Jeff your answer:** why a **list**, and not one big stack? Try `rast()` on two of the files at once. What happens? Even if it worked, what would happen to the layer names?

> ### 📌 PUSH
> Team ALS is done. **Commit and push your script to the `team-als` branch** (Git tab → Commit → Push).

> ### ⏸️ Good place to stop
> If we're out of time, this is where we stop. **We'll put the halves together next session.** Make sure both teams have pushed, and that the shapefile is in the shared folder.

---

## 🔗 Putting the halves together (if time)

> ### 📌 PULL
> Before you start, **pull**. You need the other team's latest work, and you need to know whether the shapefile and the raster list are what you agreed on.

Once both products exist, the teams join up. The goal is one table: one row per plot-year, with the field metrics and that year's lidar metrics. It looks like this. The first six columns are Team LTM's, and everything after is a layer from Team ALS's rasters (there are 116 lidar layers in all):

| plot_id | year | ba | tph | qmd | cc | `n` | `zmax` | `zmin` | `zmean` | … |
|---|---|---|---|---|---|---|---|---|---|---|
| 325 | 2021 | 10.6 | 110 | 35.0 | 56.3 | 3219.7 | 23.7 | 0.0 | 8.0 | … |
| 326 | 2021 | 24.8 | 190 | 40.8 | 94.0 | 5984.1 | 24.5 | -0.3 | 11.6 | … |
| 327 | 2021 | 9.0 | 230 | 22.3 | 66.5 | 7274.2 | 18.1 | 0.0 | 7.0 | … |
| 328 | 2021 | 20.6 | 240 | 33.1 | 79.2 | 4079.9 | 25.0 | -0.1 | 10.5 | … |
| 329 | 2021 | 14.0 | 40 | 66.8 | 7.7 | 4069.2 | 17.9 | -0.1 | 4.3 | … |

Functions to try: `st_buffer()` (plots are 18 m wide), `vect()`, [`terra::extract()`](https://rspatial.github.io/terra/reference/extract.html) (look at `fun`, `weights` and `ID`), a `for` loop over the years (collect each year's result, then stack them with `bind_rows()`).

> 💡 **Tip:** [`st_buffer()`](https://r-spatial.github.io/sf/reference/geos_unary.html) draws a circle around each point. The distance is in the units of the coordinate system, which is **meters** for UTM. So a buffer of `18` is an 18 m circle.

**Discuss as a team, then tell Jeff your answer:** why must each plot be extracted from the raster of its own year, not from all years?

> ### 📌 PUSH
> The halves are together. **Commit and push your combined-table script to your team branch**, so everyone can start the random forest from the same table.

> ### ⏸️ Good place to stop
> If we're out of time, this is where we stop. **We'll do the random forest next session.** The steps below are where we're headed.

---

## 🌳 Random forest: fit the model (next time)

With the combined table in hand, fit a random forest using the code from [codeblitz5](https://github.com/landeco-jonesctr/codeblitz5). Pick **one** response to model: `ba`, `tph`, `qmd` or `cc`. Work through the steps with your team. Everyone can run them on their own copy of the table.

### Step 1. Deal with the `NA`s

`randomForest()` can't handle `NA`, so you need to deal with them first. Don't just delete them. **Find out what they mean.**

- **Look at the values.** For each lidar column, how many are `NA`? (Try `colSums(is.na(...))`.) What does an `NA` mean in that column? Some mean "no data", but some mean "this thing doesn't exist here". For example, a plot with only two layers of vegetation has no "third peak" in its height distribution.
- **Fix the ones that are really zeros.** For the `n_return_*` columns, an `NA` means there were no returns of that order, so replace those `NA`s with `0`.
- **Then try `na.omit()`.** How many rows are left?
- **Not many left?** Some columns are mostly `NA`. Try **dropping those columns**, then run `na.omit()` again.
- **How many rows survive now? What did you drop or fix, and why?**

> 💡 **Tip:** [`is.na()`](https://stat.ethz.ch/R-manual/R-devel/library/base/html/NA.html) gives `TRUE`/`FALSE` for every value. `colSums()` of that counts the `TRUE`s in each column, and `mean()` of it gives the fraction. [`na.omit()`](https://stat.ethz.ch/R-manual/R-devel/library/stats/html/na.fail.html) drops every row that has an `NA` anywhere.

### Step 2. Split into training and validation

See codeblitz5 [Step 8](https://github.com/landeco-jonesctr/codeblitz5#step-8-split-into-training-and-validation-data). **Discuss as a team, then tell Jeff your answer:** what is the independent unit here? (The same plot appears in several years.)

### Step 3. Train the model and predict the validation data

Build the model on the training data only ([Step 2, build a random forest](https://github.com/landeco-jonesctr/codeblitz5#step-2-build-a-random-forest-model)), then predict the validation data it has never seen ([Step 9](https://github.com/landeco-jonesctr/codeblitz5#step-9-train-and-validate)).

> ### 📌 PUSH
> **Commit and push your script to your team branch.**

### Step 4. Error metrics

Calculate bias, MAE, RMSE and R² on the validation set ([Step 5, calculate error metrics](https://github.com/landeco-jonesctr/codeblitz5#step-5-calculate-error-metrics)).

### Step 5. Predicted vs. observed

Make a graph of predicted vs. observed for your metric, validation data only, with a 1:1 line ([Step 4](https://github.com/landeco-jonesctr/codeblitz5#step-4-plot-observed-vs-predicted)).

### Step 6. Which lidar metrics mattered?

Make a variable importance plot with `varImpPlot()` ([Step 6](https://github.com/landeco-jonesctr/codeblitz5#step-6-variable-importance)). Which lidar metrics mattered most? Does that match what you'd expect from codeblitz3?

> 💡 **Tip:** Here's what a variable importance plot looks like, from the codeblitz5 example. Yours will list lidar metrics instead of intensity bins.
>
> <img src="https://raw.githubusercontent.com/landeco-jonesctr/codeblitz5/main/media/step6_variable_importance.jpg" width="380" alt="Example variable importance plot from codeblitz5">

---

*Concept, examples, and flow conceptualized by JBC; assistance with compilation and drafting, and editing from Claude Sonnet 5.5.*
