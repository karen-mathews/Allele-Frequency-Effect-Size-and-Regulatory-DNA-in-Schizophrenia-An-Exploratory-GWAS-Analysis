script_path <- normalizePath(sub("--file=", "", commandArgs(trailingOnly = FALSE)[grep("--file=", commandArgs(trailingOnly = FALSE))]))
base <- dirname(dirname(script_path))

bg <- read.delim(file.path(base, "results/random_background.tsv"))

observed <- data.frame(
  annotation = c("DNase", "DNase", "H3K27ac", "H3K27ac"),
  group = c("LOW", "COMMON", "LOW", "COMMON"),
  overlaps = c(1, 0, 3, 4),
  total = c(27, 56, 27, 56)
)

output <- data.frame()

for (i in seq_len(nrow(observed))) {
  x <- observed[i, ]

  b <- bg$overlaps[
    bg$annotation == x$annotation &
    bg$group == x$group
  ]

  expected <- mean(b)
  observed_rate <- 100 * x$overlaps / x$total
  expected_rate <- 100 * expected / x$total

  fold <- if (expected > 0) x$overlaps / expected else NA_real_

  empirical_p <- (1 + sum(b >= x$overlaps)) / (length(b) + 1)

  output <- rbind(output, data.frame(
    Annotation = x$annotation,
    Group = x$group,
    Observed = x$overlaps,
    Expected = round(expected, 3),
    Observed_percent = round(observed_rate, 2),
    Expected_percent = round(expected_rate, 2),
    Fold_enrichment = round(fold, 2),
    Empirical_P = round(empirical_p, 4)
  ))
}

print(output)

write.csv(
  output,
  file.path(base, "results/background_enrichment_summary.csv"),
  row.names = FALSE
)
