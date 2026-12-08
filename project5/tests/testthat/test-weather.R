test_that("the saved weather data has the documented columns and types", {
  weather <- weather_fixture()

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

test_that("the saved weather data follows basic weather rules", {
  weather <- weather_fixture()

  expect_true(all(weather$temperature_max >= weather$temperature_min))
  expect_true(all(weather$precipitation >= 0))
  expect_true(length(unique(weather$city)) >= 5)
})

test_that("get_weather rejects invalid dates before making an API request", {
  expect_error(
    get_weather("Hangzhou", "wrong-date", "2022-01-10"),
    "YYYY-MM-DD"
  )

  expect_error(
    get_weather("Hangzhou", "2022-01-10", "2022-01-01"),
    "before or equal"
  )
})

test_that("live API functions work when explicitly requested", {
  testthat::skip_if(
    Sys.getenv("WEATHERCOMPARE_RUN_API_TESTS") != "true",
    "Set WEATHERCOMPARE_RUN_API_TESTS=true to run live API tests."
  )

  weather <- get_weather(
    "Hangzhou",
    "2022-01-01",
    "2022-01-05"
  )

  expect_equal(nrow(weather), 5)

  comparison <- get_comparison_data(
    "Berkeley",
    "Hangzhou",
    "2022-01-01",
    "2022-01-05"
  )

  expect_equal(
    sort(unique(comparison$city)),
    sort(c("Berkeley", "Hangzhou"))
  )
})
