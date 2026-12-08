#!/bin/bash
set -euo pipefail

BASE="$HOME/schizophrenia_GWAS"
INPUT="$BASE/results/window_representatives.bed"
GENOME="$BASE/data/ENCODE/hg19.chrom.sizes"
DNASE="$BASE/data/ENCODE/DNase_SKNSH_hg19.bed"
H3="$BASE/data/ENCODE/H3K27ac_SKNSH_hg19.bed"
OUTPUT="$BASE/results/random_background.tsv"

printf "replicate\tannotation\tgroup\toverlaps\ttotal\n" > "$OUTPUT"

for i in $(seq 1 100); do

    bedtools shuffle \
        -i "$INPUT" \
        -g "$GENOME" \
        -chrom \
        -seed "$i" \
        > "$BASE/results/random_positions.bed"

    for annotation in DNase H3K27ac; do

        if [ "$annotation" = "DNase" ]; then
            PEAKS="$DNASE"
        else
            PEAKS="$H3"
        fi

        bedtools intersect \
            -a "$BASE/results/random_positions.bed" \
            -b "$PEAKS" \
            -c |
        awk -F'\t' -v rep="$i" -v ann="$annotation" '
        BEGIN {OFS="\t"}
        {
            group=$5
            total[group]++
            if ($8>0) overlap[group]++
        }
        END {
            for (j=1;j<=2;j++) {
                g=(j==1) ? "LOW" : "COMMON"
                print rep, ann, g, overlap[g]+0, total[g]+0
            }
        }' >> "$OUTPUT"

    done
done

rm -f "$BASE/results/random_positions.bed"

echo "Random-background analysis complete!"
wc -l "$OUTPUT"
