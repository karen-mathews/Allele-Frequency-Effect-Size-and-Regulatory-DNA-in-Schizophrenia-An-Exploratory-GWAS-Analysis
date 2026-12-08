script_path <- normalizePath(sub("--file=", "", commandArgs(trailingOnly = FALSE)[grep("--file=", commandArgs(trailingOnly = FALSE))]))
base <- dirname(dirname(script_path))

# BIOM 5350: Schizophrenia GWAS regulatory overlap
# Exploratory comparison of representative SNPs

results <- data.frame(
  Annotation = rep(c("DNase-seq", "H3K27ac"), each=2),
  Group = rep(c("Lower frequency", "Common"), 2),
  Overlap = c(1, 0, 3, 4),
  Total = c(27, 56, 27, 56)
)

results$Percent <- 100 * results$Overlap / results$Total

write.csv(
  results,
  file.path(base, "results/regulatory_overlap_summary.csv"),
  row.names=FALSE
)

png(
  file.path(base, "figures/regulatory_overlap.png"),
  width=1200, height=800, res=150
)

values <- matrix(
  results$Percent,
  nrow=2,
  byrow=FALSE
)

barplot(
  values,
  beside=TRUE,
  names.arg=c("DNase-seq", "H3K27ac"),
  col=c("steelblue", "darkorange"),
  ylim=c(0, 16),
  ylab="SNPs overlapping regulatory regions (%)",
  main="Schizophrenia GWAS: Regulatory Overlap",
  legend.text=c("Lower frequency", "Common"),
  args.legend=list(x="topright", bty="n")
)

dev.off()

print(results)
