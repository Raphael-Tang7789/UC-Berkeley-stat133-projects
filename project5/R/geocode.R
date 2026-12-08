#' Find a city using the Open-Meteo Geocoding API
#'
#' @param city A single city name.
#'
#' @returns A data frame with the city's name, country, latitude,
#' longitude, and timezone.
#'
#' @examplesIf interactive()
#' geocode_city("Hangzhou")
#'
#' @export
geocode_city <- function(city) {
  if (!is.character(city) || length(city) != 1L || is.na(city) ||
      !nzchar(trimws(city))) {
    stop("`city` must be a single non-empty character string.", call. = FALSE)
  }

  response <- tryCatch(
    httr2::request(
      "https://geocoding-api.open-meteo.com/v1/search"
    ) |>
      httr2::req_url_query(
        name = city,
        count = 1,
        language = "en",
        format = "json"
      ) |>
      httr2::req_timeout(20) |>
      httr2::req_perform(),
    error = function(e) {
      stop(
        "Could not connect to the Open-Meteo geocoding service. Check your internet connection.",
        call. = FALSE
      )
    }
  )

  body <- httr2::resp_body_json(response)

  if (is.null(body$results) || length(body$results) == 0L) {
    stop("No city was found for `city`.", call. = FALSE)
  }

  result <- body$results[[1L]]

  tibble::tibble(
    city = as.character(result$name),
    country = as.character(result$country),
    latitude = as.numeric(result$latitude),
    longitude = as.numeric(result$longitude),
    timezone = as.character(result$timezone)
  )
}
