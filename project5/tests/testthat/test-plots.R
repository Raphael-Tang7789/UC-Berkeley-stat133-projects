test_that("plot_monthly_weather returns a ggplot object", {
  monthly <- monthly_summary(
    weather_fixture() |>
      dplyr::filter(.data$city %in% c("Berkeley", "Hangzhou"))
  )

  plot <- plot_monthly_weather(monthly)

  expect_s3_class(plot, "ggplot")
})

test_that("plot_monthly_weather rejects incomplete data", {
  expect_error(
    plot_monthly_weather(data.frame(city = "Hangzhou")),
    "Missing required columns"
  )
})

test_that("plot_daily_weather returns a ggplot object", {
  weather <- weather_fixture() |>
    dplyr::filter(
      .data$city == "Berkeley",
      .data$date >= as.Date("2020-01-01"),
      .data$date <= as.Date("2020-01-31")
    )

  plot <- plot_daily_weather(weather)

  expect_s3_class(plot, "ggplot")
})
