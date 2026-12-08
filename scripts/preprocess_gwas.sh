#!/bin/bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$PROJECT_DIR"

INPUT="$HOME/P00_Final_Project_Data/schizophrenia_GWAS/data/PGC3_SCZ_wave3.primary.autosome.public.v3.vcf.tsv.gz"
OUTDIR="${OUTDIR:-$PROJECT_DIR/results}"

mkdir -p "$OUTDIR"

TMPDIR_WORK=$(mktemp -d)
trap 'rm -rf "$TMPDIR_WORK"' EXIT

# STEP 1: Extract genome-wide significant variants

zcat "$INPUT" |
awk -F'\t' '
BEGIN {OFS="\t"}
$1=="CHROM" {
    print
    next
}
/^#/ {next}
NF==16 && $2!="" && $11!="NA" && $11+0 < 5e-8 {
    print
}
' > "$TMPDIR_WORK/significant_variants.tsv"

# STEP 2: Calculate MAF and absolute beta

awk -F'\t' '
BEGIN {OFS="\t"}
NR==1 {
    print $0, "MAF", "ABS_BETA"
    next
}
{
    fcon=$7+0
    maf=(fcon<0.5) ? fcon : 1-fcon
    absbeta=($9<0) ? -$9 : $9

    printf "%s\t%.12g\t%.15g\n", $0, maf, absbeta
}
' "$TMPDIR_WORK/significant_variants.tsv" \
> "$TMPDIR_WORK/significant_with_maf.tsv"

# STEP 3: Calculate shared effect-size interval

awk -F'\t' '
NR==1 {next}
{
    if ($17<0.05) {
        if (!seen_low || $18<low_min) low_min=$18
        if (!seen_low || $18>low_max) low_max=$18
        seen_low=1
    } else {
        if (!seen_common || $18<common_min) common_min=$18
        if (!seen_common || $18>common_max) common_max=$18
        seen_common=1
    }
}
END {
    if (!seen_low || !seen_common) exit 1

    lower=(low_min>common_min) ? low_min : common_min
    upper=(low_max<common_max) ? low_max : common_max

    if (lower>upper) exit 1

    printf "%.15g %.15g\n", lower, upper
}
' "$TMPDIR_WORK/significant_with_maf.tsv" \
> "$TMPDIR_WORK/shared_bounds.txt"

read -r LOWER UPPER < "$TMPDIR_WORK/shared_bounds.txt"

# STEP 4: Select variants within shared effect-size range

awk -F'\t' -v lower="$LOWER" -v upper="$UPPER" '
BEGIN {OFS="\t"}
NR==1 {
    print
    next
}
$18>=lower && $18<=upper {
    print
}
' "$TMPDIR_WORK/significant_with_maf.tsv" \
> "$TMPDIR_WORK/shared_effect_variants.tsv"

# STEP 5: Write outputs

cp "$TMPDIR_WORK/significant_variants.tsv" \
   "$OUTDIR/significant_variants.tsv"

cp "$TMPDIR_WORK/significant_with_maf.tsv" \
   "$OUTDIR/significant_with_maf.tsv"

cp "$TMPDIR_WORK/shared_effect_variants.tsv" \
   "$OUTDIR/shared_effect_variants.tsv"

echo "Preprocessing complete."
echo "Shared effect-size interval: $LOWER - $UPPER"

echo "Significant variants: $(($(wc -l < "$OUTDIR/significant_variants.tsv")-1))"

echo "Variants with MAF and effect size: $(($(wc -l < "$OUTDIR/significant_with_maf.tsv")-1))"

echo "Shared-effect variants: $(($(wc -l < "$OUTDIR/shared_effect_variants.tsv")-1))"
