## code to prepare `weather_data` dataset goes here
# Build the weather_data dataset for the package.

devtools::load_all()

cities <- c(
  "Berkeley",
  "Hangzhou",
  "Tokyo",
  "London",
  "Sydney"
)

periods <- tibble::tibble(
  start_date = c(
    "2020-01-01",
    "2021-01-01",
    "2022-01-01"
  ),
  end_date = c(
    "2020-12-31",
    "2021-12-31",
    "2022-12-31"
  )
)

weather_data <- tidyr::crossing(
  city = cities,
  periods
) |>
  dplyr::mutate(
    weather = purrr::pmap(
      list(.data$city, .data$start_date, .data$end_date),
      get_weather
    )
  ) |>
  dplyr::pull(.data$weather) |>
  dplyr::bind_rows()

usethis::use_data(
  weather_data,
  overwrite = TRUE
)
