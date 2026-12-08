#!/bin/bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$PROJECT_DIR"

awk -F'\t' '
BEGIN {OFS="\t"}
NR>1 {
    group=($17<0.05) ? "LOW" : "COMMON"
    window=int(($3-1)/250000)
    key=group ":" $1 ":" window

    if (!(key in best) || $11+0 < best[key]) {
        best[key]=$11+0
        row[key]=group OFS $1 OFS $3 OFS $2 OFS $11 OFS $17 OFS $18
    }
}
END {
    print "GROUP", "CHROM", "POS", "SNP", "PVAL", "MAF", "ABS_BETA"

    for (key in row)
        print row[key]
}' results/shared_effect_variants.tsv |
sort -k2,2n -k3,3n -k1,1 \
> results/window_representatives.tsv

echo "Window representatives generated:"
awk -F'\t' '
NR>1 {count[$1]++}
END {
    print "LOW:", count["LOW"]+0
    print "COMMON:", count["COMMON"]+0
    print "TOTAL:", NR-1
}' results/window_representatives.tsv

# Convert window representatives to BED format for bedtools
awk -F'\t' '
BEGIN {OFS="\t"}
NR>1 {
    print "chr"$2, $3-1, $3, $4, $1, $6, $7
}' results/window_representatives.tsv \
> results/window_representatives.bed

echo "BED file generated: results/window_representatives.bed"
