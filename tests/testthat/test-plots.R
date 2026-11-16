test_that("plot_weather_dual_axis returns a ggplot object", {
  weather <- get_weather(
    "Hangzhou",
    "2020-01-01",
    "2022-12-31"
  )

  monthly <- monthly_summary(weather)
  plot <- plot_weather_dual_axis(monthly)

  expect_s3_class(plot, "ggplot")
})

test_that("plot_weather_dual_axis rejects incomplete data", {
  expect_error(
    plot_weather_dual_axis(data.frame(city = "Hangzhou")),
    "Missing required columns"
  )
})

test_that("plot_daily_weather returns a ggplot object", {
  weather <- get_weather(
    "Berkeley",
    "2020-01-01",
    "2020-01-31"
  )

  plot <- plot_daily_weather(weather)

  expect_s3_class(plot, "ggplot")
})
