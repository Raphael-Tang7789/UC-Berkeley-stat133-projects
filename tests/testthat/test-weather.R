test_that("get_weather returns the documented columns and types", {
  weather <- get_weather(
    "Hangzhou",
    "2022-01-01",
    "2022-01-10"
  )

  expect_s3_class(weather$date, "Date")
  expect_type(weather$city, "character")
  expect_type(weather$temperature_max, "double")
  expect_type(weather$temperature_min, "double")
  expect_type(weather$precipitation, "double")

  expect_named(
    weather,
    c(
      "date",
      "city",
      "temperature_max",
      "temperature_min",
      "precipitation"
    )
  )
})


test_that("get_weather returns one row per requested day", {
  weather <- get_weather(
    "Hangzhou",
    "2022-01-01",
    "2022-01-10"
  )

  expect_equal(nrow(weather), 10)
  expect_true(all(weather$temperature_max >= weather$temperature_min))
  expect_true(all(weather$precipitation >= 0))
})


test_that("get_weather rejects invalid dates", {
  expect_error(
    get_weather("Hangzhou", "wrong-date", "2022-01-10"),
    "YYYY-MM-DD"
  )

  expect_error(
    get_weather("Hangzhou", "2022-01-10", "2022-01-01"),
    "before or equal"
  )
})


test_that("get_comparison_data returns both cities", {
  data <- get_comparison_data(
    "Berkeley",
    "Hangzhou",
    "2022-01-01",
    "2022-01-05"
  )

  expect_equal(
    sort(unique(data$city)),
    sort(c("Berkeley", "Hangzhou"))
  )

  expect_equal(nrow(data), 10)
})
