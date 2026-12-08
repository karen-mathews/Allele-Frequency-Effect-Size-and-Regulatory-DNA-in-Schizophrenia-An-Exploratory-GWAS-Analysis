script_path <- normalizePath(sub("--file=", "", commandArgs(trailingOnly = FALSE)[grep("--file=", commandArgs(trailingOnly = FALSE))]))
base <- dirname(dirname(script_path))
# Schizophrenia GWAS: Observed vs Expected Regulatory Overlap


# Read actual background enrichment results
d <- read.csv(
  file.path(base, "results/background_enrichment_summary.csv")
)

# Arrange rows in a consistent order
d$Annotation <- factor(
  d$Annotation,
  levels=c("DNase", "H3K27ac")
)

d$Group <- factor(
  d$Group,
  levels=c("LOW", "COMMON")
)

d <- d[order(d$Annotation, d$Group), ]

# Create figure
png(
  file.path(base, "figures/regulatory_enrichment.png"),
  width=1800,
  height=900,
  res=180
)

par(mfrow=c(1,2), mar=c(5,5,4,1), oma=c(0,0,2,0))

for (annotation in c("DNase", "H3K27ac")) {

  x <- d[d$Annotation == annotation, ]

  # Two bars for each frequency group:
  # observed overlap and random-background expectation
  values <- rbind(
    x$Observed_percent,
    x$Expected_percent
  )

  rownames(values) <- c("Observed", "Expected")

  positions <- barplot(
    values,
    beside=TRUE,
    col=c("steelblue", "lightblue"),
    names.arg=c("Lower frequency", "Common"),
    ylim=c(0,15),
    ylab="SNPs overlapping regulatory regions (%)",
    main=annotation,
    las=1,
    cex.names=0.85
  )

  # Add percentages above bars
  text(
    positions,
    values + 0.45,
    labels=sprintf("%.2f%%", values),
    cex=0.65
  )

  # Add fold-enrichment and empirical P-value
  for (j in 1:nrow(x)) {
    label <- paste0(
      "Fold: ", sprintf("%.2f", x$Fold_enrichment[j]), "x",
      "\nP = ", sprintf("%.4f", x$Empirical_P[j])
    )

    text(
      mean(positions[,j]),
      max(values[,j]) + 2,
      labels=label,
      cex=0.68
    )
  }

  legend(
    "topright",
    legend=c("Observed", "Expected (random background)"),
    fill=c("steelblue", "lightblue"),
    bty="n",
    cex=0.7
  )
}

mtext(
  "Schizophrenia GWAS: Regulatory Enrichment",
  outer=TRUE,
  cex=1.3,
  font=2
)

dev.off()

print(d)
cat("\nFigure 3 saved successfully!\n")
