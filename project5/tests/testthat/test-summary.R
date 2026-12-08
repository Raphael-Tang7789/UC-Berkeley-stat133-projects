test_that("weather_summary returns one row per city", {
  summary <- weather_summary(weather_fixture())

  expect_equal(nrow(summary), 5)
  expect_named(
    summary,
    c(
      "city",
      "observations",
      "mean_temperature",
      "total_precipitation",
      "rainy_days",
      "maximum_temperature",
      "minimum_temperature"
    )
  )
  expect_true(all(summary$total_precipitation >= 0))
  expect_true(all(summary$rainy_days >= 0))
})

test_that("weather_summary rejects invalid data", {
  expect_error(
    weather_summary(1:10),
    "data frame"
  )

  expect_error(
    weather_summary(data.frame(city = "Berkeley")),
    "Missing required columns"
  )
})
