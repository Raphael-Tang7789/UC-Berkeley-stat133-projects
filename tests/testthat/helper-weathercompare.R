weather_fixture <- function() {
  utils::data(
    "weather_data",
    package = "weathercompare",
    envir = environment()
  )

  weather_data
}
