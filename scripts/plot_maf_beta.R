script_path <- normalizePath(sub("--file=", "", commandArgs(trailingOnly = FALSE)[grep("--file=", commandArgs(trailingOnly = FALSE))]))
base <- dirname(dirname(script_path))

# BIOM 5350: MAF versus absolute effect size
# Data: PGC 2022 schizophrenia GWAS

d <- read.table(
  file.path(base, "results/significant_with_maf.tsv"),
  header=TRUE,
  sep="\t",
  stringsAsFactors=FALSE
)

d$GROUP <- ifelse(d$MAF < 0.05,
                  "Lower frequency (MAF < 5%)",
                  "Common (MAF >= 5%)")

png(
  file.path(base, "figures/maf_vs_effect_size.png"),
  width=1200, height=800, res=150
)

plot(
  d$MAF,
  d$ABS_BETA,
  pch=16,
  cex=0.4,
  col=ifelse(d$MAF < 0.05,
             "darkorange",
             rgb(0.2, 0.4, 0.7, alpha=0.15)),
  xlab="Minor allele frequency (MAF)",
  ylab="Absolute effect size (|BETA|)",
  main="Schizophrenia GWAS: Allele Frequency vs Effect Size"
)

abline(v=0.05, col="red", lty=2, lwd=2)

legend(
  "topright",
  legend=c("Lower frequency", "Common"),
  col=c("darkorange", "steelblue"),
  pch=16,
  bty="n"
)

dev.off()
