#' Daily weather data for five cities
#'
#' A dataset containing daily weather observations retrieved from the
#' Open-Meteo Historical Weather API for Berkeley, Hangzhou, Tokyo,
#' London, and Sydney.
#'
#' @format A data frame with rows for daily observations and 5 columns:
#' \describe{
#'   \item{date}{The date of the observation.}
#'   \item{city}{The city name.}
#'   \item{temperature_max}{Daily maximum temperature in degrees Celsius.}
#'   \item{temperature_min}{Daily minimum temperature in degrees Celsius.}
#'   \item{precipitation}{Daily precipitation in millimeters.}
#' }
#'
#' @source Open-Meteo Historical Weather API,
#' https://open-meteo.com/en/docs/historical-weather-api
"weather_data"