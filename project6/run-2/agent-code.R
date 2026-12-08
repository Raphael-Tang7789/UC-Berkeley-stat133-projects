print(c(readxl = requireNamespace("readxl", quietly = TRUE), openxlsx = requireNamespace("openxlsx", quietly = TRUE), tidyverse = requireNamespace("tidyverse", quietly = TRUE)))
if (requireNamespace("readxl", quietly = TRUE)) {
  path <- files[1]
  print(readxl::excel_sheets(path))
  print(readxl::read_excel(path, sheet = "County", n_max = 8))
  print(readxl::read_excel(path, sheet = "County", n_max = 0))
}
path <- files[1]
print(readxl::read_excel(path, sheet = "Readme"))
county <- readxl::read_excel(path, sheet = "County")
print(dim(county))
print(dplyr::glimpse(county))
print(county |> dplyr::filter(`Data Year` == 2026) |> dplyr::count(Quarter, name = "rows"))
print(county |> dplyr::filter(`Data Year` == 2026) |> dplyr::summarise(rows = dplyr::n(), units = sum(`Number of Vehicles`), fuels = dplyr::n_distinct(FUEL_TYPE)))
county <- readxl::read_excel(files[1], sheet = "County")
key <- c("Data Year", "Quarter", "COUNTY", "FUEL_TYPE", "MAKE", "MODEL")
print(county |> dplyr::summarise(duplicate_key_rows = sum(duplicated(dplyr::pick(dplyr::all_of(key)))), total_rows = dplyr::n(), missing_cells = sum(is.na(dplyr::pick(dplyr::everything())))))
print(county |> dplyr::filter(`Data Year` == 2026) |> dplyr::distinct(Quarter) |> dplyr::arrange(Quarter))
print(county |> dplyr::filter(`Data Year` == 2026) |> dplyr::count(FUEL_TYPE, wt = `Number of Vehicles`, name = "vehicles") |> dplyr::arrange(dplyr::desc(vehicles)))
##The County sheet is quarterly, county-by-make/model/fuel-type aggregates; the key fields have no duplicate combinations, and 2026 currently includes Q1–Q2. The sheet only contains ZEV sales, so I’m checking the official source for the all-light-duty sales denominator before reporting the share.

county <- readxl::read_excel(files[1], sheet = "County")
zev26 <- county |> dplyr::filter(`Data Year` == 2026) |> dplyr::group_by(FUEL_TYPE) |> dplyr::summarise(vehicles = sum(`Number of Vehicles`), .groups = "drop")
print(zev26)

print(county |> dplyr::filter(`Data Year` == 2026) |> dplyr::summarise(total_rows = dplyr::n(), counties = dplyr::n_distinct(COUNTY), makes = dplyr::n_distinct(MAKE), models = dplyr::n_distinct(MODEL), quarterly_vehicles = sum(`Number of Vehicles`), max_quarter = max(Quarter)))

print(county |> dplyr::filter(`Data Year` == 2026) |> dplyr::group_by(Quarter) |> dplyr::summarise(vehicles = sum(`Number of Vehicles`), .groups = "drop"))

#The County sheet records **aggregated counts, not one row per vehicle**. One row is a unique combination of year, quarter, county, fuel type, make, and model; `Number of Vehicles` gives the count for that combination. I checked that those six fields have **0 duplicate combinations** across 77,898 rows, and the sheet has no missing cells. For 2026, the data includes Q1 and Q2, through June 30.

#| Fuel type | New vehicles, 2026 YTD |
#| --- | --- |
#| Electric | 132,453 |
#| PHEV | 18,901 |
#| Hydrogen | 171 |
#| Total | 151,525 |

#The CEC defines ZEVs in this dataset to include electric, plug-in hybrid, and fuel-cell vehicles. The workbook contains these ZEV counts but **does not include sales of all new light-duty vehicles**, so it lacks the denominator needed to calculate their share. That share would be `151,525 / total new light-duty vehicle sales in California, Q1–Q2 2026 × 100`.

#Here’s the R check and calculation:
library(readxl)
library(dplyr)

county <- read_excel("data/New_ZEV_Sales_Last_updated_07-17-2026_ada.xlsx",
                     sheet = "County")

key <- c("Data Year", "Quarter", "COUNTY", "FUEL_TYPE", "MAKE", "MODEL")

# Check whether the proposed row key uniquely identifies each record
county |>
  count(across(all_of(key))) |>
  filter(n > 1)

# Confirm 2026 coverage and total vehicles by fuel type
county |>
  filter(`Data Year` == 2026) |>
  group_by(FUEL_TYPE) |>
  summarise(vehicles = sum(`Number of Vehicles`), .groups = "drop")
#CEC source: [Zero-emission vehicle and infrastructure statistics](https://www.energy.ca.gov/data-reports/energy-almanac/zero-emission-vehicle-and-infrastructure-statistics-collection).