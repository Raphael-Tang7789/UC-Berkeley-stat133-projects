test_that("monthly_summary returns monthly columns", {
  weather <- weather_fixture() |>
    dplyr::filter(.data$city == "Hangzhou")

  monthly <- monthly_summary(weather)

  expect_named(
    monthly,
    c(
      "city",
      "month",
      "month_name",
      "mean_temperature",
      "mean_precipitation",
      "mean_rainy_days"
    )
  )

  expect_equal(nrow(monthly), 12)
  expect_true(all(monthly$month %in% 1:12))
  expect_true(all(monthly$mean_precipitation >= 0))
})

test_that("monthly_summary warns about incomplete months", {
  weather <- weather_fixture() |>
    dplyr::filter(
      .data$city == "Hangzhou",
      .data$date >= as.Date("2022-01-01"),
      .data$date <= as.Date("2022-01-10")
    )

  expect_warning(
    monthly_summary(weather),
    "fewer than 28 days"
  )
})

test_that("monthly_summary rejects invalid data", {
  expect_error(
    monthly_summary(1:10),
    "data frame"
  )

  expect_error(
    monthly_summary(data.frame(city = "Hangzhou")),
    "Missing required columns"
  )
})
