test_that("plot_monthly_weather returns a ggplot object", {
  weather <- get_weather(
    "Hangzhou",
    "2020-01-01",
    "2022-12-31"
  )

  monthly <- monthly_summary(weather)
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
  weather <- get_weather(
    "Berkeley",
    "2020-01-01",
    "2020-01-31"
  )

  plot <- plot_daily_weather(weather)

  expect_s3_class(plot, "ggplot")
})
