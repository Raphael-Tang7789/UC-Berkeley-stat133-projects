#' Plot monthly temperature and precipitation together
#'
#' @importFrom rlang .data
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
