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

For example, the following call retrieves daily weather data for
Berkeley:

``` r
get_weather("Berkeley", "2020-01-01", "2022-12-31")
```

A typical result contains the date, city, maximum temperature, minimum
temperature, and precipitation.

The first rows of the saved Berkeley result are:

``` r
weather_data |>
  filter(.data$city == "Berkeley") |>
  slice_head(n = 6)
```

    # A tibble: 6 × 5
      date       city     temperature_max temperature_min precipitation
      <date>     <chr>              <dbl>           <dbl>         <dbl>
    1 2020-01-01 Berkeley            16.5             5.6           0  
    2 2020-01-02 Berkeley            14.6             6.1           0  
    3 2020-01-03 Berkeley            14.3             5.1           0  
    4 2020-01-04 Berkeley            13.3             6.3           0.7
    5 2020-01-05 Berkeley            13.4             4.3           0  
    6 2020-01-06 Berkeley            14               2.8           0  

The package can also retrieve and combine data for any two cities:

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

The saved package dataset contains five cities:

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

## Analysis

We compare Berkeley and Hangzhou using daily weather data from 2020
through 2022. The daily data are summarized by calendar month across the
three years.

``` r
comparison_data <- weather_data |>
  filter(.data$city %in% c("Berkeley", "Hangzhou"))

comparison_monthly <- monthly_summary(comparison_data)
```

First, we visualize Berkeley alone to show its seasonal temperature and
precipitation pattern:

``` r
berkeley_monthly <- comparison_monthly |>
  filter(.data$city == "Berkeley")

plot_weather_dual_axis(
  berkeley_monthly,
  start_date = "2020-01-01",
  end_date = "2022-12-31"
)
```

![Monthly average temperature and precipitation in Berkeley,
2020-2022.](man/figures/README-unnamed-chunk-8-1.png)

The monthly summary for both cities is shown below:

``` r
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
plot_weather_dual_axis(
  comparison_monthly,
  start_date = "2020-01-01",
  end_date = "2022-12-31"
)
```

![Monthly average temperature and precipitation in Berkeley and
Hangzhou, 2020-2022.](man/figures/README-unnamed-chunk-10-1.png)

The monthly summary averages weather conditions for the same calendar
month across the three years. This makes it possible to compare seasonal
patterns between Berkeley and Hangzhou.

The plot shows that the two cities have different seasonal temperature
and precipitation patterns. The main limitation is that the data come
from Open-Meteo weather models rather than a single local weather
station, and a three-year period may not represent long-term climate
conditions.

## Testing

The package tests cover typical inputs, edge cases, and errors.

Typical input tests check that `get_weather()` returns the documented
columns and data types, that the number of rows matches the requested
date range, and that `get_comparison_data()` returns data for both
cities.

Edge-case tests include short date ranges and incomplete monthly data.
`monthly_summary()` warns when the data cover fewer than 28 days.

Error tests check invalid date formats, reversed date ranges, missing
columns, and invalid data-frame inputs.

The plotting function is tested to ensure that it returns a `ggplot`
object.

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
