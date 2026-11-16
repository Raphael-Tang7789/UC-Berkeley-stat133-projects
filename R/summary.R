#' Summarize weather data by city
#'
#' @importFrom rlang .data
#'
#' @param data A data frame returned by [get_weather()].
#'
#' @returns A data frame with one row per city containing the number of
#' observations, average temperature, total precipitation, rainy days,
#' maximum temperature, and minimum temperature.
#'
#' @examplesIf interactive()
#' weather_summary(weather_data)
#'
#' @export
weather_summary <- function(data) {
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

  data |>
    dplyr::mutate(
      temperature_mean = (
        .data$temperature_max + .data$temperature_min
      ) / 2,
      rainy_day = .data$precipitation > 0
    ) |>
    dplyr::group_by(.data$city) |>
    dplyr::summarise(
      observations = dplyr::n(),
      mean_temperature = mean(
        .data$temperature_mean,
        na.rm = TRUE
      ),
      total_precipitation = sum(
        .data$precipitation,
        na.rm = TRUE
      ),
      rainy_days = sum(.data$rainy_day, na.rm = TRUE),
      maximum_temperature = max(
        .data$temperature_max,
        na.rm = TRUE
      ),
      minimum_temperature = min(
        .data$temperature_min,
        na.rm = TRUE
      ),
      .groups = "drop"
    ) |>
    dplyr::arrange(.data$city)
}
