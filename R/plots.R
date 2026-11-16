#' Plot monthly temperature and precipitation together
#'
#' @importFrom rlang .data .env
#'
#' @param data A data frame returned by [monthly_summary()].
#' @param start_date Optional start date shown in the plot subtitle.
#' @param end_date Optional end date shown in the plot subtitle.
#'
#' @returns A ggplot object with temperature lines and precipitation bars.
#'
#' @examplesIf interactive()
#' plot_weather_dual_axis(comparison_monthly)
#'
#' @export
plot_weather_dual_axis <- function(
    data,
    start_date = NULL,
    end_date = NULL) {
  required_columns <- c(
    "city",
    "month",
    "mean_temperature",
    "mean_precipitation"
  )

  missing_columns <- setdiff(required_columns, names(data))

  if (length(missing_columns) > 0L) {
    stop(
      "Missing required columns: ",
      paste(missing_columns, collapse = ", "),
      call. = FALSE
    )
  }

  max_temperature <- max(
    data$mean_temperature,
    na.rm = TRUE
  )

  max_precipitation <- max(
    data$mean_precipitation,
    na.rm = TRUE
  )

  if (max_precipitation <= 0) {
    stop(
      "Precipitation must contain at least one positive value.",
      call. = FALSE
    )
  }

  scale_factor <- max_temperature / max_precipitation

  plot_data <- data |>
    dplyr::mutate(
      precipitation_scaled = (
        .data$mean_precipitation * scale_factor
      )
    )
  
  subtitle_text <- NULL
  if (!is.null(start_date) && !is.null(end_date)) {
    subtitle_text <- paste(
    "Data from",
    start_date,
    "to",
    end_date
  )
}
  ggplot2::ggplot(
    plot_data,
    ggplot2::aes(x = .data$month)
  ) +
    ggplot2::geom_col(
      ggplot2::aes(
        y = .data$precipitation_scaled,
        fill = .data$city
      ),
      position = ggplot2::position_dodge(width = 0.8),
      alpha = 0.35,
      width = 0.7
    ) +
    ggplot2::geom_line(
      ggplot2::aes(
        y = .data$mean_temperature,
        color = .data$city,
        group = .data$city
      ),
      linewidth = 1
    ) +
    ggplot2::geom_point(
      ggplot2::aes(
        y = .data$mean_temperature,
        color = .data$city
      ),
      size = 2
    ) +
    ggplot2::scale_x_continuous(
      breaks = 1:12,
      labels = month.abb
    ) +
    ggplot2::scale_y_continuous(
      name = "Average temperature (degrees C)",
      sec.axis = ggplot2::sec_axis(
        ~ . / scale_factor,
        name = "Average precipitation (mm)"
      )
    ) +
    ggplot2::labs(
      title = "Monthly Temperature and Precipitation",
      subtitle = subtitle_text,
      x = "Month",
      color = "City",
      fill = "City"
    )+
    ggplot2::theme_minimal()
}

#' Plot daily temperature and precipitation for one city
#'
#' @param data A data frame returned by [get_weather()].
#' @param city Optional city to plot when `data` contains multiple cities.
#' @param start_date Optional first date to include.
#' @param end_date Optional last date to include.
#'
#' @returns A ggplot object with daily temperature and precipitation.
#'
#' @examplesIf interactive()
#' daily <- get_weather("Berkeley", "2020-01-01", "2020-01-31")
#' plot_daily_weather(daily)
#'
#' @export
plot_daily_weather <- function(
    data,
    city = NULL,
    start_date = NULL,
    end_date = NULL) {
  required_columns <- c(
    "date",
    "city",
    "temperature_max",
    "temperature_min",
    "precipitation"
  )

  missing_columns <- setdiff(required_columns, names(data))

  if (length(missing_columns) > 0L) {
    stop(
      "Missing required columns: ",
      paste(missing_columns, collapse = ", "),
      call. = FALSE
    )
  }

  plot_data <- data

  if (!is.null(city)) {
    if (!is.character(city) || length(city) != 1L || is.na(city)) {
      stop("`city` must be a single city name.", call. = FALSE)
    }

    requested_city <- city

    plot_data <- plot_data |>
      dplyr::filter(.data$city == .env$requested_city)
  }

  if (dplyr::n_distinct(plot_data$city) != 1L) {
    stop(
      "`data` must contain exactly one city, or `city` must be provided.",
      call. = FALSE
    )
  }

  if (!is.null(start_date)) {
    start_date <- as.Date(start_date, format = "%Y-%m-%d")
    plot_data <- plot_data |>
      dplyr::filter(.data$date >= start_date)
  }

  if (!is.null(end_date)) {
    end_date <- as.Date(end_date, format = "%Y-%m-%d")
    plot_data <- plot_data |>
      dplyr::filter(.data$date <= end_date)
  }

  if (nrow(plot_data) == 0L) {
    stop("No observations remain after filtering the data.", call. = FALSE)
  }

  max_temperature <- max(
    (plot_data$temperature_max + plot_data$temperature_min) / 2,
    na.rm = TRUE
  )

  max_precipitation <- max(plot_data$precipitation, na.rm = TRUE)

  if (!is.finite(max_precipitation) || max_precipitation <= 0) {
    stop(
      "Precipitation must contain at least one positive value.",
      call. = FALSE
    )
  }

  if (!is.finite(max_temperature) || max_temperature <= 0) {
    stop("Temperature must contain a positive value.", call. = FALSE)
  }

  scale_factor <- max_temperature / max_precipitation

  plot_data <- plot_data |>
    dplyr::mutate(
      temperature_mean = (
        .data$temperature_max + .data$temperature_min
      ) / 2,
      precipitation_scaled = .data$precipitation * scale_factor
    )

  city_name <- unique(plot_data$city)

  ggplot2::ggplot(plot_data, ggplot2::aes(x = .data$date)) +
    ggplot2::geom_col(
      ggplot2::aes(y = .data$precipitation_scaled),
      fill = "steelblue",
      alpha = 0.45
    ) +
    ggplot2::geom_line(
      ggplot2::aes(y = .data$temperature_mean),
      color = "firebrick",
      linewidth = 1
    ) +
    ggplot2::geom_point(
      ggplot2::aes(y = .data$temperature_mean),
      color = "firebrick",
      size = 1.5
    ) +
    ggplot2::scale_x_date(
      date_breaks = "1 week",
      labels = function(x) {
        english_months <- c(
          "Jan", "Feb", "Mar", "Apr", "May", "Jun",
          "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"
        )
        paste(
          english_months[as.integer(format(x, "%m"))],
          format(x, "%d")
        )
      }
    ) +
    ggplot2::scale_y_continuous(
      name = "Average temperature (degrees C)",
      sec.axis = ggplot2::sec_axis(
        ~ . / scale_factor,
        name = "Precipitation (mm)"
      )
    ) +
    ggplot2::labs(
      title = paste("Daily Weather in", city_name),
      x = "Date"
    ) +
    ggplot2::theme_minimal() +
    ggplot2::theme(
      axis.text.x = ggplot2::element_text(angle = 45, hjust = 1)
    )
}
