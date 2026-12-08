# weathercompare
Raphael Tang

<!--
About this file
&#10;This file renders to README.md, your repo's front page on GitHub. Render it
with the Preview button (or `quarto render project.qmd`), then commit and
push project.qmd, README.md, and man/figures/ (your plots). Change `title`
to your package's name, and leave the rest of the YAML as it is.
&#10;Fill in the five sections below as Part 5 of the assignment describes.
Give each plot's chunk a `fig-cap`: it becomes the plot's alt text.
&#10;The setup chunk loads your package with load_all(), so the README uses
your latest code. Load your other packages there too.
&#10;The README must render without the API: offline, and without a key. Your
analysis uses the data set you stored in Part 3. For anything that calls
the API, and for test() and check(), run it at the console, show the code
with `eval: false`, and paste the output below it in a plain code block.
&#10;Never put an API key in this file. Comments like this one don't show up
on GitHub.
-->

## Overview

`weathercompare` retrieves daily weather data from the Open-Meteo API
and compares any two cities selected by the user. It provides daily
weather data, monthly temperature summaries, and monthly precipitation
comparisons.

## Installation

Install the development version of `weathercompare` from GitHub:

``` r
remotes::install_github("Raphael-Tang7789/weathercompare")
```

## Usage

The package can retrieve daily weather data for any city and compare two
cities over the same date range.

### `geocode_city()`

`geocode_city()` searches the Open-Meteo Geocoding API and returns a
city’s name, country, latitude, longitude, and timezone.

``` r
geocode_city("Hangzhou")
```

A typical result has one row and five columns:

``` text
# A tibble: 1 x 5
  city     country latitude longitude timezone
  <chr>    <chr>      <dbl>     <dbl> <chr>
1 Hangzhou China       30.3      120.2 Asia/Shanghai
```

### `get_weather()`

`get_weather()` uses a city name and date range to retrieve daily
maximum temperature, minimum temperature, and precipitation.

``` r
get_weather("Berkeley", "2020-01-01", "2022-12-31")
```

A typical result contains the date, city, maximum temperature, minimum
temperature, and precipitation.

The package can also retrieve and combine data for any two cities:

### `get_comparison_data()`

`get_comparison_data()` calls `get_weather()` for two cities and
combines the two daily datasets into one data frame.

``` r
get_comparison_data(
  "Berkeley",
  "Hangzhou",
  "2020-01-01",
  "2022-12-31"
)
```

The first rows returned for each city are:

``` r
weather_data |>
  filter(.data$city %in% c("Berkeley", "Hangzhou")) |>
  group_by(.data$city) |>
  slice_head(n = 3) |>
  ungroup()
```

    # A tibble: 6 × 5
      date       city     temperature_max temperature_min precipitation
      <date>     <chr>              <dbl>           <dbl>         <dbl>
    1 2020-01-01 Berkeley            16.5             5.6           0  
    2 2020-01-02 Berkeley            14.6             6.1           0  
    3 2020-01-03 Berkeley            14.3             5.1           0  
    4 2020-01-01 Hangzhou             9.7            -2.4           0  
    5 2020-01-02 Hangzhou            11.8             6.6           1.6
    6 2020-01-03 Hangzhou            10.3             7.9           4.2

## The `weather_data` dataset

`weather_data` is the saved daily dataset included with the package. It
was created by calling the package’s own `get_weather()` function 15
times: five cities over three one-year periods from 2020 through 2022.
The dataset lets the README and package examples work without making new
API requests.

The five cities are Berkeley, Hangzhou, Tokyo, London, and Sydney. The
data contain one row per city and date, with the following variables:

- `date`: date of the observation;
- `city`: city name;
- `temperature_max`: daily maximum temperature in degrees Celsius;
- `temperature_min`: daily minimum temperature in degrees Celsius;
- `precipitation`: daily precipitation in millimeters.

The dataset can be loaded with:

``` r
data(weather_data)
```

For example, the first three observations for every city are:

``` r
weather_data |>
  group_by(.data$city) |>
  slice_head(n = 3) |>
  ungroup()
```

    # A tibble: 15 × 5
       date       city     temperature_max temperature_min precipitation
       <date>     <chr>              <dbl>           <dbl>         <dbl>
     1 2020-01-01 Berkeley            16.5             5.6           0  
     2 2020-01-02 Berkeley            14.6             6.1           0  
     3 2020-01-03 Berkeley            14.3             5.1           0  
     4 2020-01-01 Hangzhou             9.7            -2.4           0  
     5 2020-01-02 Hangzhou            11.8             6.6           1.6
     6 2020-01-03 Hangzhou            10.3             7.9           4.2
     7 2020-01-01 London               6.6             1.8           0  
     8 2020-01-02 London              10.1             5.7           0  
     9 2020-01-03 London              10.8             3.3           3.1
    10 2020-01-01 Sydney              24.2            19.4           0  
    11 2020-01-02 Sydney              25.4            20.3           0.7
    12 2020-01-03 Sydney              29              20.9           1.9
    13 2020-01-01 Tokyo                8.3             1.2           0  
    14 2020-01-02 Tokyo               11.6             0             0  
    15 2020-01-03 Tokyo               10.4            -1.3           0  

The full dataset documentation is available with:

``` r
?weather_data
```

The following functions use this daily dataset for local summaries and
visualizations:

### `monthly_summary()`

`monthly_summary()` converts daily data into calendar-month summaries.
It returns average temperature, average precipitation, and average rainy
days for each city and month.

``` r
berkeley_hangzhou_monthly <- weather_data |>
  filter(.data$city %in% c("Berkeley", "Hangzhou")) |>
  monthly_summary()

berkeley_hangzhou_monthly |>
  slice_head(n = 6)
```

    # A tibble: 6 × 6
      city     month month_name mean_temperature mean_precipitation mean_rainy_days
      <chr>    <dbl> <fct>                 <dbl>              <dbl>           <dbl>
    1 Berkeley     1 Jan                    9.80             110.             12.2 
    2 Berkeley     2 Feb                   10.6               37.3             6.25
    3 Berkeley     3 Mar                   10.8               99.2            14.2 
    4 Berkeley     4 Apr                   13.1               20.5             5.5 
    5 Berkeley     5 May                   15.4               17.9             5.75
    6 Berkeley     6 Jun                   17.0                2.75            1.5 

### `weather_summary()`

`weather_summary()` provides one overall summary row for each city,
including the number of observations, average temperature, total
precipitation, rainy days, and temperature extremes.

``` r
weather_summary(weather_data)
```

    # A tibble: 5 × 7
      city     observations mean_temperature total_precipitation rainy_days
      <chr>           <int>            <dbl>               <dbl>      <int>
    1 Berkeley         1461             14.2               2178.        312
    2 Hangzhou         1461             18.0               6728.        834
    3 London           1461             11.4               2992.        903
    4 Sydney           1461             17.4               4946.        887
    5 Tokyo            1461             16.1               6477.        796
    # ℹ 2 more variables: maximum_temperature <dbl>, minimum_temperature <dbl>

### `plot_daily_weather()`

`plot_daily_weather()` creates a daily plot for one city. The x-axis
shows dates, precipitation is shown with bars, and average temperature
is shown with a line.

``` r
berkeley_daily <- weather_data |>
  filter(.data$city == "Berkeley")

plot_daily_weather(
  berkeley_daily,
  start_date = "2020-01-01",
  end_date = "2020-01-31"
)
```

![](man/figures/README-unnamed-chunk-11-1.png)

### `plot_monthly_weather()`

`plot_monthly_weather()` creates a monthly plot with temperature lines
and precipitation bars on separate y-axes.

``` r
plot_monthly_weather(
  berkeley_hangzhou_monthly,
  start_date = "2020-01-01",
  end_date = "2022-12-31"
)
```

![](man/figures/README-unnamed-chunk-12-1.png)

## Analysis

### Question 1: How does Berkeley’s weather vary across different periods?

We first examine Berkeley’s daily weather during January 2020. Using a
shorter time period makes daily changes in temperature and precipitation
easier to see.

``` r
berkeley_daily <- weather_data |>
  filter(.data$city == "Berkeley")
```

``` r
plot_daily_weather(
  berkeley_daily,
  start_date = "2020-01-01",
  end_date = "2020-01-31"
)
```

![Daily average temperature and precipitation in Berkeley during January
2020.](man/figures/README-unnamed-chunk-14-1.png)

The daily plot shows short-term variation in Berkeley’s temperature and
precipitation. Precipitation is more irregular than temperature, with
some days having much larger values than the surrounding days.

To summarize the same city at a broader time scale, we next aggregate
Berkeley’s weather for one year, 2020, by calendar month.

``` r
berkeley_2020 <- berkeley_daily |>
  filter(
    .data$date >= as.Date("2020-01-01"),
    .data$date <= as.Date("2020-12-31")
  )

berkeley_2020_monthly <- monthly_summary(berkeley_2020)

berkeley_2020_monthly
```

    # A tibble: 12 × 6
       city     month month_name mean_temperature mean_precipitation mean_rainy_days
       <chr>    <dbl> <fct>                 <dbl>              <dbl>           <dbl>
     1 Berkeley     1 Jan                    9.51               44.7              16
     2 Berkeley     2 Feb                   11.8                 0                 0
     3 Berkeley     3 Mar                   11.0                61.1              18
     4 Berkeley     4 Apr                   13.7                24.2               4
     5 Berkeley     5 May                   16.4                27.7              10
     6 Berkeley     6 Jun                   17.8                 0                 0
     7 Berkeley     7 Jul                   17.3                 0                 0
     8 Berkeley     8 Aug                   19.7                 0                 0
     9 Berkeley     9 Sep                   20.6                 0                 0
    10 Berkeley    10 Oct                   19.5                 0.3               2
    11 Berkeley    11 Nov                   12.2                20.6               4
    12 Berkeley    12 Dec                   10.1                43.3              10

``` r
plot_monthly_weather(
  berkeley_2020_monthly,
  start_date = "2020-01-01",
  end_date = "2020-12-31"
)
```

![Monthly average temperature and precipitation in Berkeley during
2020.](man/figures/README-unnamed-chunk-16-1.png)

The monthly summary makes Berkeley’s seasonal pattern easier to
interpret than the daily plot alone. It also shows how daily
observations can be aggregated into a compact yearly overview.

### Question 2: How does Berkeley’s weather compare with another city in the world?

Next, we compare Berkeley with Hangzhou using monthly summaries. The
monthly values are averages across the same calendar month from 2020
through 2022.

``` r
comparison_data <- weather_data |>
  filter(.data$city %in% c("Berkeley", "Hangzhou"))

comparison_monthly <- monthly_summary(comparison_data)

comparison_monthly
```

    # A tibble: 24 × 6
       city     month month_name mean_temperature mean_precipitation mean_rainy_days
       <chr>    <dbl> <fct>                 <dbl>              <dbl>           <dbl>
     1 Berkeley     1 Jan                    9.80            110.              12.2 
     2 Berkeley     2 Feb                   10.6              37.3              6.25
     3 Berkeley     3 Mar                   10.8              99.2             14.2 
     4 Berkeley     4 Apr                   13.1              20.5              5.5 
     5 Berkeley     5 May                   15.4              17.9              5.75
     6 Berkeley     6 Jun                   17.0               2.75             1.5 
     7 Berkeley     7 Jul                   17.0               0.1              0.5 
     8 Berkeley     8 Aug                   18.8               0.575            1.25
     9 Berkeley     9 Sep                   19.1               5.38             3.25
    10 Berkeley    10 Oct                   17.1              48.3              5.25
    # ℹ 14 more rows

``` r
plot_monthly_weather(
  comparison_monthly,
  start_date = "2020-01-01",
  end_date = "2022-12-31"
)
```

![Monthly average temperature and precipitation in Berkeley and
Hangzhou, 2020-2022.](man/figures/README-unnamed-chunk-18-1.png)

The monthly comparison highlights differences in seasonal temperature
and precipitation patterns between Berkeley and Hangzhou. A limitation
is that the data come from Open-Meteo weather models rather than a
single local weather station, and three years may not represent
long-term climate.

### Extension: How does the weather of one city compare with another city in the world?

The same functions can compare any two cities included in the saved
dataset. For example, we compare London and Tokyo below.

``` r
extension_data <- weather_data |>
  filter(.data$city %in% c("London", "Tokyo"))

extension_monthly <- monthly_summary(extension_data)

extension_monthly
```

    # A tibble: 24 × 6
       city   month month_name mean_temperature mean_precipitation mean_rainy_days
       <chr>  <dbl> <fct>                 <dbl>              <dbl>           <dbl>
     1 London     1 Jan                    4.88               63.3            17.2
     2 London     2 Feb                    6.35               53.4            17.2
     3 London     3 Mar                    7.37               55.7            19.8
     4 London     4 Apr                    8.97               34.7            14  
     5 London     5 May                   12.6                54.0            17.2
     6 London     6 Jun                   16.6                70.4            19.2
     7 London     7 Jul                   18.1                59.5            20  
     8 London     8 Aug                   18.3                53.6            20.5
     9 London     9 Sep                   16.4                45.2            17.2
    10 London    10 Oct                   12.6               113.             23.5
    # ℹ 14 more rows

``` r
plot_monthly_weather(
  extension_monthly,
  start_date = "2020-01-01",
  end_date = "2022-12-31"
)
```

![Monthly average temperature and precipitation in London and Tokyo,
2020-2022.](man/figures/README-unnamed-chunk-20-1.png)

This extension demonstrates that `weathercompare` is not limited to
Berkeley: users can compare the monthly seasonal patterns of any two
cities available in the data.

## Testing

The package tests cover typical inputs, edge cases, and errors.

Typical input tests check that `get_weather()` returns the documented
columns and data types using the saved package dataset, that the number
of rows follows the documented rules, and that `get_comparison_data()`
returns data for both cities when live API tests are enabled.

Edge-case tests include short date ranges and incomplete monthly data.
`monthly_summary()` warns when the data cover fewer than 28 days.

Error tests check invalid date formats, reversed date ranges, missing
columns, and invalid data-frame inputs.

The plotting function is tested to ensure that it returns a `ggplot`
object. The live API tests are skipped by default so that the test suite
also works offline; set `WEATHERCOMPARE_RUN_API_TESTS=true` to run them
explicitly.

``` r
devtools::test()
devtools::check()
```

══ Results ═══════════════════════════════════════════════════════════
Duration: 4.3 s

\[ FAIL 0 \| WARN 0 \| SKIP 0 \| PASS 22 \]

── R CMD check results ───────────────────── weathercompare 0.1.0 ────
Duration: 26.5s

0 errors ✔ \| 0 warnings ✔ \| 0 notes ✔
