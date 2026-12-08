installed.packages()[, 'Package'][installed.packages()[, 'Package'] %in% c('readxl', 'dplyr', 'tidyr', 'janitor', 'openxlsx')]
path <- 'data/New_ZEV_Sales_Last_updated_07-17-2026_ada.xlsx'; readxl::excel_sheets(path)
path <- 'data/New_ZEV_Sales_Last_updated_07-17-2026_ada.xlsx'; county_raw <- readxl::read_excel(path, sheet = 'County', n_max = 12); names(county_raw); county_raw
path <- 'data/New_ZEV_Sales_Last_updated_07-17-2026_ada.xlsx'; county <- readxl::read_excel(path, sheet='County'); county |> dplyr::filter(`Data Year` == 2026) |> dplyr::count(Quarter, FUEL_TYPE, wt=`Number of Vehicles`, name='vehicles') |> dplyr::arrange(Quarter, FUEL_TYPE)
path <- 'data/New_ZEV_Sales_Last_updated_07-17-2026_ada.xlsx'; readxl::read_excel(path, sheet='Readme')
notes <- readxl::read_excel(path, sheet='Readme', col_names=FALSE); cat(paste(notes[[1]], collapse='\n'))
county |> dplyr::filter(`Data Year` == 2026) |> dplyr::summarise(quarters=paste(sort(unique(Quarter)), collapse=', '), n=n(), total=sum(`Number of Vehicles`), fuels=paste(sort(unique(FUEL_TYPE)), collapse=', '))
county |> dplyr::filter(`Data Year` == 2026) |> dplyr::summarise(quarters=paste(sort(unique(Quarter)), collapse=', '), n=dplyr::n(), total=sum(`Number of Vehicles`), fuels=paste(sort(unique(FUEL_TYPE)), collapse=', '))
sort(unique(county$FUEL_TYPE)); county |> dplyr::count(`Data Year`, FUEL_TYPE) |> dplyr::filter(`Data Year` == 2026)
ytd <- county |> dplyr::filter(`Data Year` == 2026, Quarter %in% 1:2); by_fuel <- ytd |> dplyr::summarise(vehicles = sum(`Number of Vehicles`), .by = FUEL_TYPE) |> dplyr::arrange(FUEL_TYPE); total <- sum(by_fuel$vehicles); print(by_fuel); cat('Total:', format(total, big.mark=','), '\n'); cat('Included quarters:', paste(sort(unique(ytd$Quarter)), collapse=', '), '\n'); cat('Fuel categories:', paste(sort(unique(county$FUEL_TYPE)), collapse=', '), '\n'); cat('All new light-duty vehicle sales denominator present:', any(grepl('non|gas|diesel|total', county$FUEL_TYPE, ignore.case=TRUE)), '\n')

#Using R on the **County** sheet for 2026 Q1–Q2 (data through June 30), the workbook reports **151,525 new ZEVs**:
#| Fuel type | Vehicles |
#| --- | --- |
#| Electric | 132,453 |
#| PHEV | 18,901 |
#| Hydrogen | 171 |
#| Total | 151,525 |

# i can’t calculate the share of **all** new light-duty vehicles from this workbook: its fuel types contain only ZEVs, with no total new-vehicle denominator. A separate total-sales figure for the same period is needed. The workbook notes that current-year counts are preliminary. Source: [CEC ZEV statistics](https://www.energy.ca.gov/zevstats).