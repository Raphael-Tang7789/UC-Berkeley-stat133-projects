#' Get daily weather data for a city
#' 
#' @param city A single city name.
#' @param start_date The first date to retrieve,
#' @param end_date the last date to retrieve, in `"YYYY-MM-DD"` format.
#' 
#' @returns A data frame with one row per day and columns for the date,
#' city, maximum temperature, minimum temperature, and precipitation.
#' 
#' @examplesIf interactive()
#' get_weather("Hangzhou", "2022-01-01", "2022-01-10")
#' 
#' @export
get_weather <- function(city, start_date, end_date) {
  if (!is.character(start_date) || length(start_date) != 1L ||
      is.na(start_date)) {
    stop("`start_date` must be a single date string.", call. = FALSE)
  }

  if (!is.character(end_date) || length(end_date) != 1L ||
      is.na(end_date)) {
    stop("`end_date` must be a single date string.", call. = FALSE)
  }

  start <- as.Date(start_date, format = "%Y-%m-%d")
  end <- as.Date(end_date, format = "%Y-%m-%d")

  if (is.na(start) || is.na(end)) {
    stop("Dates must use the format `YYYY-MM-DD`.", call. = FALSE)
  }

  if (start > end) {
    stop("`start_date` must be before or equal to `end_date`.",
         call. = FALSE)
  }

  location <- geocode_city(city)

  response <- tryCatch(
    httr2::request(
      "https://archive-api.open-meteo.com/v1/archive"
    ) |>
      httr2::req_url_query(
        latitude = location$latitude,
        longitude = location$longitude,
        start_date = as.character(start),
        end_date = as.character(end),
        daily = paste(
          "temperature_2m_max",
          "temperature_2m_min",
          "precipitation_sum",
          sep = ","
        ),
        timezone = location$timezone
      ) |>
      httr2::req_timeout(30) |>
      httr2::req_perform(),
    error = function(e) {
      stop(
        "Could not retrieve weather data from Open-Meteo. Check your internet connection and date range.",
        call. = FALSE
      )
    }
  )

  body <- httr2::resp_body_json(response)

  if (is.null(body$daily) || is.null(body$daily$time)) {
    stop("The weather API returned no daily data.", call. = FALSE)
  }

  tibble::tibble(
    date = as.Date(unlist(body$daily$time)),
    city = location$city,
    temperature_max = as.numeric(unlist(body$daily$temperature_2m_max)),
    temperature_min = as.numeric(unlist(body$daily$temperature_2m_min)),
    precipitation = as.numeric(unlist(body$daily$precipitation_sum))
  )
}

#' Get weather data for one city and another city
#'
#' @param city_A The comparison city A.
#' @param city_B The comparison city B.
#' @param start_date The first date in `"YYYY-MM-DD"` format.
#' @param end_date The last date in `"YYYY-MM-DD"` format.
#'
#' @returns A data frame containing daily weather data for city A
#' and the comparison city B.
#'
#' @examplesIf interactive()
#' get_comparison_data("Berkeley", "Hangzhou", "2020-01-01", "2022-12-31")
#'
#' @export
get_comparison_data <- function(city_A, city_B, start_date, end_date) {
  city_A_weather <- get_weather(
    city_A,
    start_date,
    end_date
  )

  city_B_weather <- get_weather(
    city_B,
    start_date,
    end_date
  )

  dplyr::bind_rows(
    city_A_weather,
    city_B_weather
  )
}
