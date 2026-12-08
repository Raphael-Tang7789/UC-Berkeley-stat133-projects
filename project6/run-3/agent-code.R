# R translation of the agent's run-3 Python cleaning code.

library(dplyr)
library(tidyr)
library(readr)

source_file <- "data/state_g24_sov_data_by_g24_srprec.csv"
output_file <- "data/clean/ca_2024_us_house_votes_by_district.csv"

# Read the raw SR-precinct data.
raw <- read_csv(source_file, show_col_types = FALSE)

cat("Rows:", nrow(raw), "Columns:", ncol(raw), "\n")
cat("Districts:", paste(sort(unique(raw$CDDIST)), collapse = ", "), "\n")
cat("Duplicate SRPREC_KEY values:", sum(duplicated(raw$SRPREC_KEY)), "\n")

vote_cols <- grep("^CNG", names(raw), value = TRUE)
print(vote_cols)

# Convert the masked value *** to NA before numeric conversion.
# This preserves suppression as missing rather than treating it as zero.
precincts <- raw |>
  filter(CDDIST >= 1, CDDIST <= 52) |>
  select(CDDIST, all_of(vote_cols)) |>
  mutate(across(
    all_of(vote_cols),
    ~ {
      value <- as.character(.x)
      value[value == "***"] <- NA_character_
      as.numeric(value)
    }
  ))

# Count suppressed precincts by congressional district.
suppressed_by_district <- raw |>
  filter(CDDIST >= 1, CDDIST <= 52) |>
  mutate(
    suppressed = if_any(
      all_of(vote_cols),
      ~ as.character(.x) == "***"
    )
  ) |>
  group_by(CDDIST) |>
  summarize(
    suppressed_precincts = sum(suppressed),
    .groups = "drop"
  )

# Aggregate numeric vote counts by congressional district.
district_votes <- precincts |>
  group_by(CDDIST) |>
  summarize(
    across(all_of(vote_cols), ~ sum(.x, na.rm = TRUE)),
    .groups = "drop"
  )

# Convert the wide candidate columns to the agent's long output format.
clean_votes <- district_votes |>
  pivot_longer(
    cols = all_of(vote_cols),
    names_to = "candidate_code",
    values_to = "reported_votes"
  ) |>
  filter(reported_votes > 0) |>
  mutate(
    congressional_district = as.integer(CDDIST),
    party = sub("^CNG([A-Z]+).*", "\\1", candidate_code),
    candidate_slot = as.integer(sub("^.*([0-9]+)$", "\\1", candidate_code))
  ) |>
  select(congressional_district, candidate_code, party, candidate_slot,
         reported_votes) |>
  left_join(
    suppressed_by_district |>
      rename(congressional_district = CDDIST),
    by = "congressional_district"
  ) |>
  arrange(congressional_district, candidate_code)

write_csv(clean_votes, output_file)

# Checks corresponding to the agent's Python assertions.
stopifnot(n_distinct(clean_votes$congressional_district) == 52)
stopifnot(min(clean_votes$congressional_district) == 1)
stopifnot(max(clean_votes$congressional_district) == 52)
stopifnot(!any(duplicated(clean_votes[c("congressional_district", "candidate_code")])))
stopifnot(all(clean_votes$reported_votes > 0))

cat(
  "Wrote", output_file, ":", nrow(clean_votes),
  "candidate-district rows across",
  n_distinct(clean_votes$congressional_district), "districts.\n"
)
cat(
  "Suppressed precincts:", sum(suppressed_by_district$suppressed_precincts),
  "; CDDIST = 0 was excluded.\n"
)
print(head(clean_votes, 10))
