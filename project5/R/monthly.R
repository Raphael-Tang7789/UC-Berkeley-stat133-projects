#' Summarize daily weather data by month
#'
#' @importFrom rlang .data
#'
#' @param data A data frame returned by [get_weather()].
#'
#' @returns A data frame with one row per city and calendar month.
#' The output contains average temperature, average precipitation,
#' and average number of rainy days.
#'
#' @examplesIf interactive()
#' weather <- get_weather("Hangzhou", "2020-01-01", "2022-12-31")
#' monthly_summary(weather)
#'
#' @export
monthly_summary <- function(data) {
  required_columns <- c(
    "date",
    "city",
    "temperature_max",
    "temperature_min",
    "precipitation"
  )

  if (!is.data.frame(data)) {
    stop("`data` must be a data frame.", call. = FALSE)
  }

  missing_columns <- setdiff(required_columns, names(data))

  if (length(missing_columns) > 0L) {
    stop(
      "Missing required columns: ",
      paste(missing_columns, collapse = ", "),
      call. = FALSE
    )
  }

  if (nrow(data) < 28L) {
  warning(
    "The data cover fewer than 28 days, so monthly summaries may be incomplete.",
    call. = FALSE
  )
}
  daily_data <- data |>
    dplyr::mutate(
      year = lubridate::year(.data$date),
      month = lubridate::month(.data$date),
      temperature_mean = (
        .data$temperature_max + .data$temperature_min
      ) / 2,
      rainy_day = .data$precipitation > 0
    )

  monthly_by_year <- daily_data |>
    dplyr::group_by(.data$city, .data$year, .data$month) |>
    dplyr::summarise(
      mean_temperature = mean(
        .data$temperature_mean,
        na.rm = TRUE
      ),
      total_precipitation = sum(
        .data$precipitation,
        na.rm = TRUE
      ),
      rainy_days = sum(
        .data$rainy_day,
        na.rm = TRUE
      ),
      .groups = "drop"
    )

  monthly_by_year |>
    dplyr::group_by(.data$city, .data$month) |>
    dplyr::summarise(
      mean_temperature = mean(
        .data$mean_temperature,
        na.rm = TRUE
      ),
      mean_precipitation = mean(
        .data$total_precipitation,
        na.rm = TRUE
      ),
      mean_rainy_days = mean(
        .data$rainy_days,
        na.rm = TRUE
      ),
      .groups = "drop"
    ) |>
    dplyr::mutate(
      month_name = factor(
        month.abb[.data$month],
        levels = month.abb
      )
    ) |>
    dplyr::select(
      dplyr::all_of(c(
        "city",
        "month",
        "month_name",
        "mean_temperature",
        "mean_precipitation",
        "mean_rainy_days"
      ))
    ) |>
    dplyr::arrange(.data$city, .data$month)
}
