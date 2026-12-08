# Load the packages you use here.
library(tidyverse)
library(readxl)
library(sf)

# Read and audit the 2024 General Election data at the SR-precinct level.
sov_raw <- read_csv(
  "data/state_g24_sov_data_by_g24_srprec.csv",
  show_col_types = FALSE
)

raw_dimensions <- tibble(rows = nrow(sov_raw), columns = ncol(sov_raw))

column_types <- tibble(
  variable = names(sov_raw),
  class_before = map_chr(sov_raw, ~ class(.x)[1]),
  missing_values = map_int(sov_raw, ~ sum(is.na(.x))),
  distinct_values = map_int(sov_raw, ~ n_distinct(.x))
)

type_summary <- column_types |>
  count(class_before, name = "number_of_columns")

missing_summary <- sov_raw |>
  summarise(across(everything(), ~ sum(is.na(.x)))) |>
  pivot_longer(everything(), names_to = "variable", values_to = "missing_values") |>
  filter(missing_values > 0) |>
  arrange(desc(missing_values))

duplicate_precinct <- sov_raw |>
  count(COUNTY, SRPREC, ELECTION, name = "n_records") |>
  filter(n_records > 1)

duplicate_rows <- sov_raw |>
  semi_join(duplicate_precinct, by = c("COUNTY", "SRPREC", "ELECTION"))

unique_key_check <- tibble(
  check = c(
    "SRPREC_KEY is unique",
    "COUNTY + SRPREC + ELECTION is unique"
  ),
  duplicate_records = c(
    sum(duplicated(sov_raw$SRPREC_KEY)),
    nrow(duplicate_rows)
  )
)

geography_summary <- sov_raw |>
  summarise(
    n_counties = n_distinct(COUNTY),
    n_srprec = n_distinct(SRPREC_KEY),
    n_cddist = n_distinct(CDDIST),
    n_elections = n_distinct(ELECTION),
    geography_types = n_distinct(GEO_TYPE)
  )

negative_values <- sov_raw |>
  summarise(across(where(is.numeric), ~ sum(.x < 0, na.rm = TRUE))) |>
  pivot_longer(everything(), names_to = "variable", values_to = "negative_count") |>
  filter(negative_count > 0)

vote_checks <- sov_raw |>
  summarise(
    negative_totreg = sum(TOTREG < 0, na.rm = TRUE),
    negative_totvote = sum(TOTVOTE < 0, na.rm = TRUE),
    votes_over_registration = sum(TOTVOTE > TOTREG, na.rm = TRUE)
  )

value_checks <- tibble(
  check = c(
    "ELECTION is g24",
    "GEO_TYPE is srprec",
    "COUNTY has 58 values",
    "CDDIST is between 1 and 52",
    "TOTREG is non-negative",
    "TOTVOTE is non-negative",
    "TOTVOTE does not exceed TOTREG"
  ),
  problem_count = c(
    sum(sov_raw$ELECTION != "g24", na.rm = TRUE),
    sum(sov_raw$GEO_TYPE != "srprec", na.rm = TRUE),
    if_else(n_distinct(sov_raw$COUNTY) == 58, 0L, 1L),
    sum(sov_raw$CDDIST < 1 | sov_raw$CDDIST > 52, na.rm = TRUE),
    sum(sov_raw$TOTREG < 0, na.rm = TRUE),
    sum(sov_raw$TOTVOTE < 0, na.rm = TRUE),
    sum(sov_raw$TOTVOTE > sov_raw$TOTREG, na.rm = TRUE)
  )
)

# Preserve the raw data and make geographic identifiers explicit character data.
sov_clean <- sov_raw |>
  mutate(
    COUNTY = as.character(COUNTY), FIPS = as.character(FIPS),
    SRPREC = as.character(SRPREC), SRPREC_KEY = as.character(SRPREC_KEY),
    ELECTION = as.character(ELECTION), GEO_TYPE = as.character(GEO_TYPE),
    CDDIST = as.character(CDDIST)
  )

clean_dimensions <- tibble(rows = nrow(sov_clean), columns = ncol(sov_clean))
write_csv(sov_clean, "data/clean/sov_clean.csv")

official_raw <- read_excel("data/g24-results-by-district.xlsx", sheet = "Representative in Congress", col_names = FALSE) |>
  mutate(across(everything(), as.character))

district_starts <- which(str_detect(coalesce(official_raw$...1, ""), "^[0-9]+(st|nd|rd|th) Congressional District$"))

parse_official_block <- function(start_row, end_row) {
  block <- official_raw[start_row:end_row, ]
  district <- str_extract(block$...1[1], "[0-9]+") |> as.integer()
  total_row <- block |> filter(...1 == "District Totals")
  tibble(
    CDDIST = sprintf("%02d", district),
    official_candidate_1 = as.numeric(total_row$...2[1]),
    official_candidate_2 = as.numeric(total_row$...3[1])
  ) |> mutate(official_total = official_candidate_1 + official_candidate_2)
}

official_district_totals <- map_dfr(seq_along(district_starts), ~ parse_official_block(
  district_starts[.x],
  if (.x < length(district_starts)) district_starts[.x + 1] - 1 else nrow(official_raw)
))

candidates <- read_csv("data/g24-candidates-by-district.csv", show_col_types = FALSE)
cng_candidate_map <- candidates |>
  filter(DISTRICT_TYPE == "CNG") |>
  transmute(CDDIST = DISTRICT, vote_column = FIELD, candidate = NAME)

district_vote_long <- sov_clean |>
  mutate(CDDIST = sprintf("%02d", as.integer(CDDIST))) |>
  filter(CDDIST %in% cng_candidate_map$CDDIST) |>
  select(CDDIST, all_of(cng_candidate_map$vote_column)) |>
  pivot_longer(-CDDIST, names_to = "vote_column", values_to = "votes") |>
  mutate(votes = parse_number(as.character(votes))) |>
  group_by(CDDIST, vote_column) |>
  summarise(votes = sum(votes, na.rm = TRUE), .groups = "drop")

precinct_district_totals <- district_vote_long |>
  group_by(CDDIST) |>
  summarise(precinct_total = sum(votes), .groups = "drop")

district_total_comparison <- official_district_totals |>
  select(CDDIST, official_total) |>
  left_join(precinct_district_totals, by = "CDDIST") |>
  mutate(difference = precinct_total - official_total, agrees = difference == 0)

same_party_districts <- cng_candidate_map |>
  mutate(party = case_when(
    str_detect(vote_column, "DEM") ~ "DEM",
    str_detect(vote_column, "REP") ~ "REP",
    TRUE ~ "OTHER"
  )) |>
  count(CDDIST, party, name = "candidates_in_party") |>
  filter(party != "OTHER", candidates_in_party >= 2) |>
  arrange(CDDIST, party)

same_party_rows <- sov_clean |>
  mutate(CDDIST = sprintf("%02d", as.integer(CDDIST))) |>
  filter(CDDIST %in% cng_candidate_map$CDDIST) |>
  mutate(
    dem_same_party = parse_number(coalesce(as.character(CNGDEM01), "0")) > 0 & parse_number(coalesce(as.character(CNGDEM02), "0")) > 0,
    rep_same_party = parse_number(coalesce(as.character(CNGREP01), "0")) > 0 & parse_number(coalesce(as.character(CNGREP02), "0")) > 0,
    same_party_contest = dem_same_party | rep_same_party
  )

same_party_counts <- tibble(
  unit = c("Precincts", "Counties", "Districts"),
  count = c(
    n_distinct(same_party_rows$SRPREC_KEY[same_party_rows$same_party_contest]),
    n_distinct(same_party_rows$COUNTY[same_party_rows$same_party_contest]),
    n_distinct(same_party_rows$CDDIST[same_party_rows$same_party_contest])
  )
)

precinct_size_summary <- sov_clean |>
  summarise(
    minimum = min(TOTVOTE, na.rm = TRUE),
    first_quartile = quantile(TOTVOTE, 0.25, na.rm = TRUE),
    median = median(TOTVOTE, na.rm = TRUE),
    mean = mean(TOTVOTE, na.rm = TRUE),
    third_quartile = quantile(TOTVOTE, 0.75, na.rm = TRUE),
    maximum = max(TOTVOTE, na.rm = TRUE)
  )

precinct_size_plot <- ggplot(sov_clean, aes(x = TOTVOTE)) +
  geom_histogram(bins = 40, fill = "steelblue", color = "white") +
  scale_x_continuous(labels = scales::comma) +
  labs(x = "Total votes in an SR precinct", y = "Number of SR precincts", title = "Distribution of total votes across SR precincts") +
  theme_minimal()

district_partisan_results <- district_vote_long |>
  mutate(
    party = case_when(
      str_detect(vote_column, "DEM") ~ "Democratic",
      str_detect(vote_column, "REP") ~ "Republican",
      TRUE ~ "Other"
    )
  ) |>
  filter(party %in% c("Democratic", "Republican")) |>
  group_by(CDDIST, party) |>
  summarise(votes = sum(votes, na.rm = TRUE), .groups = "drop") |>
  pivot_wider(names_from = party, values_from = votes, values_fill = 0) |>
  mutate(
    total_two_party = Democratic + Republican,
    democratic_share = Democratic / total_two_party,
    republican_share = Republican / total_two_party,
    winner = if_else(Democratic > Republican, "Democratic", "Republican")
  )

partisan_seats <- district_partisan_results |>
  count(winner, name = "seats") |>
  mutate(
    party = winner,
    seat_share = seats / sum(seats)
  ) |>
  select(party, seats, seat_share)

partisan_vote_totals <- district_partisan_results |>
  summarise(
    Democratic = sum(Democratic),
    Republican = sum(Republican)
  ) |>
  pivot_longer(everything(), names_to = "party", values_to = "votes") |>
  mutate(
    two_party_vote_share = votes / sum(votes)
  )

partisan_summary <- partisan_seats |>
  left_join(partisan_vote_totals, by = "party") |>
  arrange(desc(seat_share))

mean_median_result <- district_partisan_results |>
  summarise(
    mean_democratic_share = mean(democratic_share),
    median_democratic_share = median(democratic_share),
    mean_median_score = mean_democratic_share - median_democratic_share
  )

district_partisan_results <- district_partisan_results |>
  mutate(
    winning_threshold = floor(total_two_party / 2) + 1,
    democratic_wasted = if_else(
      winner == "Democratic",
      Democratic - winning_threshold,
      Democratic
    ),
    republican_wasted = if_else(
      winner == "Republican",
      Republican - winning_threshold,
      Republican
    )
  )

efficiency_gap_result <- district_partisan_results |>
  summarise(
    democratic_wasted = sum(democratic_wasted),
    republican_wasted = sum(republican_wasted),
    total_two_party_votes = sum(total_two_party),
    efficiency_gap =
      (republican_wasted - democratic_wasted) / total_two_party_votes
  )

democratic_share_plot <- ggplot(
  district_partisan_results,
  aes(x = democratic_share)
) +
  geom_histogram(bins = 12, fill = "steelblue", color = "white") +
  geom_vline(
    xintercept = mean_median_result$mean_democratic_share,
    color = "red",
    linetype = "dashed"
  ) +
  geom_vline(
    xintercept = mean_median_result$median_democratic_share,
    color = "darkgreen",
    linetype = "dashed"
  ) +
  scale_x_continuous(labels = scales::percent) +
  labs(
    x = "Democratic two-party vote share",
    y = "Number of districts",
    title = "Democratic vote shares across congressional districts",
    subtitle = "Red line: mean; green line: median"
  ) +
  theme_minimal()

wasted_votes_long <- district_partisan_results |>
  select(CDDIST, democratic_wasted, republican_wasted) |>
  pivot_longer(
    cols = c(democratic_wasted, republican_wasted),
    names_to = "party",
    values_to = "wasted_votes"
  ) |>
  mutate(
    party = recode(
      party,
      democratic_wasted = "Democratic",
      republican_wasted = "Republican"
    )
  )

wasted_votes_plot <- ggplot(
  wasted_votes_long,
  aes(x = CDDIST, y = wasted_votes, fill = party)
) +
  geom_col(position = "dodge") +
  scale_y_continuous(labels = scales::comma) +
  labs(
    x = "Congressional district",
    y = "Wasted votes",
    fill = "Party",
    title = "Wasted votes by congressional district"
  ) +
  theme_minimal()

# Approach A: allocate SR-precinct votes to AB604 districts by area share.
precinct_party_votes <- sov_clean |>
  transmute(
    SRPREC_KEY = as.character(SRPREC_KEY),
    dem_votes = parse_number(as.character(CNGDEM01)) + parse_number(as.character(CNGDEM02)),
    rep_votes = parse_number(as.character(CNGREP01)) + parse_number(as.character(CNGREP02))
  ) |>
  group_by(SRPREC_KEY) |>
  summarise(
    dem_votes = sum(dem_votes, na.rm = TRUE),
    rep_votes = sum(rep_votes, na.rm = TRUE),
    .groups = "drop"
  )

sr_geom <- st_read(
  "data/shapefiles/SRPREC/srprec_state_g24_v01_shp.shp",
  quiet = TRUE
) |>
  st_make_valid() |>
  st_transform(3310) |>
  st_set_precision(1) |>
  st_make_valid()

sr_geom <- sr_geom |>
  mutate(SRPREC_KEY = as.character(SRPREC_KEY))

ab604_geom <- st_read(
  "data/shapefiles/AB604/AB604/AB604.shp",
  quiet = TRUE
) |>
  st_make_valid() |>
  st_transform(3310) |>
  st_set_precision(1) |>
  st_make_valid() |>
  select(DISTRICT)

sr_votes <- sr_geom |>
  inner_join(precinct_party_votes, by = "SRPREC_KEY") |>
  mutate(
    sr_area = as.numeric(st_area(geometry))
  )

part5_missing_geometry <- precinct_party_votes |>
  anti_join(
    sr_geom |> st_drop_geometry() |> distinct(SRPREC_KEY),
    by = "SRPREC_KEY"
  )

part5_intersections <- st_intersection(sr_votes, ab604_geom) |>
  mutate(
    intersection_area = as.numeric(st_area(geometry)),
    area_share = intersection_area / sr_area,
    allocated_dem = dem_votes * area_share,
    allocated_rep = rep_votes * area_share
  )

part5_district_results <- part5_intersections |>
  st_drop_geometry() |>
  group_by(DISTRICT) |>
  summarise(
    dem_votes = sum(allocated_dem, na.rm = TRUE),
    rep_votes = sum(allocated_rep, na.rm = TRUE),
    allocated_votes = dem_votes + rep_votes,
    .groups = "drop"
  ) |>
  mutate(
    winner = if_else(dem_votes > rep_votes, "Democratic", "Republican"),
    dem_share = dem_votes / allocated_votes,
    rep_share = rep_votes / allocated_votes
  ) |>
  arrange(as.integer(DISTRICT))

part5_original_totals <- precinct_party_votes |>
  summarise(
    original_dem_votes = sum(dem_votes),
    original_rep_votes = sum(rep_votes),
    original_total_votes = original_dem_votes + original_rep_votes
  )

part5_allocated_totals <- part5_district_results |>
  summarise(
    allocated_dem_votes = sum(dem_votes),
    allocated_rep_votes = sum(rep_votes),
    allocated_total_votes = sum(allocated_votes)
  )

part5_vote_check <- bind_cols(part5_original_totals, part5_allocated_totals) |>
  mutate(
    dem_difference = allocated_dem_votes - original_dem_votes,
    rep_difference = allocated_rep_votes - original_rep_votes,
    total_difference = allocated_total_votes - original_total_votes
  )

# Your code here.

type_summary

bslib::value_box(
  value = nrow(missing_summary),
  title = "Variables with missing values",
  theme = "primary"
)

bslib::value_box(
  value = nrow(duplicate_precinct),
  title = "Repeated county/SR precinct/election keys",
  theme = "success"
)

geography_summary

value_checks

vote_checks

unique_key_check

district_total_comparison

same_party_counts

same_party_districts

precinct_size_summary

precinct_size_plot

partisan_summary

partisan_seats

mean_median_result

democratic_share_plot

efficiency_gap_result

wasted_votes_plot

part5_district_results

part5_vote_check

part5_missing_geometry
