# Allele-Frequency-Effect-Size-and-Regulatory-DNA-in-Schizophrenia-An-Exploratory-GWAS-Analysis
# Regulatory Enrichment of Schizophrenia-Associated Genetic Variants Using GWAS and ENCODE Epigenomic Data

## Project Overview

Schizophrenia is a highly polygenic psychiatric disorder influenced by genetic variation across the human genome. While genome-wide association studies (GWAS) identify variants associated with disease susceptibility, understanding their functional and regulatory significance remains a major challenge.

This project integrates schizophrenia GWAS summary statistics from the Psychiatric Genomics Consortium (PGC) with ENCODE epigenomic annotations to investigate whether genetic variants with different allele frequencies exhibit distinct patterns of regulatory overlap.

The analysis focuses on two regulatory features:

- DNase-seq — chromatin accessibility.
- H3K27ac — histone modification associated with active promoters and enhancers.

Rather than performing a new GWAS, this project investigates the potential regulatory significance of previously identified schizophrenia-associated genetic variants.

---

## Biological Motivation

Genetic variants associated with schizophrenia differ in both allele frequency and estimated effect size.

Lower-frequency variants may exhibit larger estimated effects, while common variants often have smaller individual effects. However, whether these differences are associated with distinct regulatory properties remains an important biological question.

This project investigates:

- The relationship between minor allele frequency (MAF) and genetic effect size.
- Regulatory overlap of schizophrenia-associated variants.
- Differences in regulatory overlap between lower-frequency and common variants within a shared effect-size range.
- Regulatory enrichment relative to a random genomic background.

### Research Question

Do lower-frequency schizophrenia-associated variants exhibit greater regulatory enrichment than common variants when restricting the comparison to a shared genetic effect-size range?

---

## Data Sources

### 1. Schizophrenia GWAS Summary Statistics

Source: Psychiatric Genomics Consortium (PGC), 2022.

Reference publication:

Trubetskoy et al. (2022). Mapping genomic loci implicates genes and synaptic biology in schizophrenia. Nature.

- Schizophrenia cases: up to 76,755
- Controls: up to 243,649
- Reported schizophrenia-associated loci: 287
- Reference genome: GRCh37 (hg19)
- Total variant records analyzed: 7,585,077

Dataset:

https://doi.org/10.6084/m9.figshare.19426775

Input file:

`PGC3_SCZ_wave3.primary.autosome.public.v3.vcf.tsv.gz`

### 2. ENCODE DNase-seq

DNase-seq annotations were used to identify accessible chromatin regions in retinoic acid-treated SK-N-SH neuroblastoma cells.

- Source: ENCODE / UCSC Genome Browser
- Cell model: SK-N-SH
- Genome assembly: hg19
- Data format: narrowPeak

Input file:

`wgEncodeAwgDnaseUwSknshraUniPk.narrowPeak.gz`

Source:

https://hgdownload.soe.ucsc.edu/goldenPath/hg19/encodeDCC/wgEncodeAwgDnaseUniform/

### 3. ENCODE H3K27ac ChIP-seq

H3K27ac annotations were used to identify genomic regions associated with active regulatory elements.

- Cell model: SK-N-SH
- GEO accession: GSM2534162
- ENCODE file accession: ENCFF915CTR
- Genome assembly: hg19
- Data format: BED

Source:

https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSM2534162

Both regulatory datasets provide complementary information about potential regulatory activity in a neuronal-model cell line.

---

## Computational Workflow

**PGC Schizophrenia GWAS Summary Statistics**

↓

Genome-wide significant variant filtering

↓

Minor allele frequency and absolute effect-size calculation

↓

Allele-frequency stratification and shared effect-size filtering

↓

250-kb genomic window-based representative SNP selection

↓

BED coordinate conversion

↓

ENCODE DNase-seq and H3K27ac intersection

↓

Statistical comparison and random-background enrichment

↓

Regulatory overlap visualization and biological interpretation

---

## Methods

### 1. GWAS Variant Filtering

The original GWAS summary statistics contained approximately 7.6 million genetic variant records.

Variants were filtered using the conventional genome-wide significance threshold:

**P < 5 × 10⁻⁸**

Filtering retained 21,723 schizophrenia-associated variant records for downstream analysis.

These variants represent statistically significant associations rather than independent causal signals.

### 2. Minor Allele Frequency and Effect Size

Minor allele frequency was calculated using the reported control allele frequency (FCON).

MAF = min(FCON, 1 − FCON)

Absolute BETA was calculated to quantify the magnitude of the estimated genetic effect independently of its direction.

ABS_BETA = |BETA|

Variants were classified into:

| Frequency group | Definition | Significant variants |
|---|---|---:|
| Lower frequency | MAF < 0.05 | 136 |
| Common | MAF ≥ 0.05 | 21,587 |

The lower-frequency group showed a larger average absolute effect size.

| Frequency group | Mean absolute BETA |
|---|---:|
| Lower frequency | 0.1565 |
| Common | 0.0639 |

This pattern motivated further investigation of the regulatory properties of schizophrenia-associated variants.

### 3. Effect-Size Distribution and Confounding

Initial analysis examined the relationship between allele frequency and effect-size quartiles.

- Lower effect-size quartile: approximately 0.0488
- Upper effect-size quartile: approximately 0.0648

All 136 lower-frequency significant variants belonged to the larger-effect category.

No lower-frequency, smaller-effect variants were identified among the genome-wide significant records.

Consequently, directly comparing lower-frequency, larger-effect variants against common, smaller-effect variants would confound allele frequency with effect-size magnitude.

To reduce this issue, both frequency groups were restricted to a shared absolute effect-size range:

**0.101601 ≤ |BETA| ≤ 0.291998**

This retained:

- 132 lower-frequency variants.
- 1,689 common variants.
- 1,821 total variant records.

### 4. Genomic Window-Based SNP Selection

Nearby genetic variants may be correlated due to linkage disequilibrium (LD).

To reduce the overrepresentation of genomic regions containing many significant variants, the genome was divided into fixed 250-kb windows.

Within each occupied window and frequency group, the variant with the smallest association P-value was selected as the representative SNP.

| Frequency group | Variants in shared effect-size range | Representative SNPs |
|---|---:|---:|
| Lower frequency | 132 | 27 |
| Common | 1,689 | 56 |
| Total | 1,821 | 83 |

The final regulatory overlap analysis was performed using these 83 representative variants.

This approach reduces local redundancy but does not establish statistical independence or replace formal LD-based clumping.

### 5. Genomic Coordinate Preparation

GWAS variant coordinates were converted into BED format to enable genomic interval comparisons.

- Chromosome names standardized using the `chr` prefix.
- One-based GWAS positions converted to zero-based BED coordinates.
- GWAS and ENCODE datasets maintained in the hg19 coordinate system.

BEDTools was used to identify representative variants overlapping ENCODE regulatory regions.

### 6. Regulatory Overlap Analysis

Two independent regulatory annotations were examined:

- DNase-seq peaks representing accessible chromatin.
- H3K27ac peaks associated with active promoters and enhancers.

BEDTools intersect was used to identify variants falling within these genomic regions.

Each representative variant was classified according to its regulatory overlap status.

### 7. Statistical Comparison

Fisher's exact test was performed in R to evaluate differences in regulatory overlap between lower-frequency and common representative variants.

Separate statistical tests were performed for DNase-seq and H3K27ac annotations.

Effect-size distributions were also examined to assess comparability between the two frequency groups.

### 8. Random-Background Regulatory Enrichment

A random genomic background analysis was performed to estimate the expected regulatory overlap under genomic randomization.

100 random-background iterations were used to estimate expected overlap.

For each regulatory annotation and frequency group, the following metrics were calculated:

- Observed regulatory overlap.
- Mean expected regulatory overlap.
- Observed overlap percentage.
- Expected overlap percentage.
- Fold enrichment.
- Empirical P-value.

Fold enrichment was calculated as the ratio of observed overlap to mean expected overlap.

Empirical P-values were calculated using the proportion of randomized overlap counts greater than or equal to the observed count, with a plus-one correction.

The random-background analysis provides an exploratory estimate of regulatory enrichment relative to randomized genomic positions.

---

## Results

### 1. Relationship Between Allele Frequency and Effect Size

Lower-frequency schizophrenia-associated variants exhibited larger average estimated effect sizes than common variants.

The mean absolute BETA of lower-frequency variants was approximately 2.45 times that of common variants among genome-wide significant records.

**Figure 1 — Minor Allele Frequency vs. Absolute Effect Size**

![MAF vs Effect Size](figures/maf_vs_effect_size.png)

Interpretation:

Lower-frequency significant variants generally exhibit larger estimated effects. However, this pattern may partly reflect the statistical power required for lower-frequency variants to reach genome-wide significance.

### 2. Regulatory Overlap

| Regulatory annotation | Lower frequency (n = 27) | Common (n = 56) | Fisher's P-value |
|---|---:|---:|---:|
| DNase-seq | 1 (3.70%) | 0 (0.00%) | 0.3253 |
| H3K27ac | 3 (11.11%) | 4 (7.14%) | 0.6771 |

**Figure 2 — Regulatory Overlap Across Frequency Groups**

![Regulatory Overlap](figures/regulatory_overlap.png)

Interpretation:

Lower-frequency variants showed higher observed overlap percentages for both regulatory annotations.

However, neither comparison reached statistical significance.

The results suggest a descriptive difference in regulatory overlap, but the available data do not provide sufficient evidence to establish greater regulatory overlap among lower-frequency variants.

### 3. Observed vs. Expected Regulatory Enrichment

| Regulatory annotation | Frequency group | Fold enrichment | Empirical P-value |
|---|---|---:|---:|
| DNase-seq | Lower frequency | 6.67× | 0.1386 |
| DNase-seq | Common | 0.00× | 1.0000 |
| H3K27ac | Lower frequency | 2.80× | 0.1089 |
| H3K27ac | Common | 1.67× | 0.2277 |

**Figure 3 — Observed vs. Expected Regulatory Enrichment**

![Regulatory Enrichment](figures/regulatory_enrichment.png)

Interpretation:

- Lower-frequency variants showed a 6.67-fold observed enrichment in DNase-accessible chromatin relative to the random background.
- Lower-frequency variants showed a 2.80-fold observed enrichment in H3K27ac-associated regions.
- Common variants showed a 1.67-fold observed enrichment in H3K27ac regions.
- None of the empirical enrichment P-values reached statistical significance.

Although the observed enrichment patterns are consistent with the direction of the original hypothesis, they remain exploratory.

---

## Key Biological Insights

### 1. Allele Frequency and Genetic Effect Size Are Related

Lower-frequency schizophrenia-associated variants exhibited larger estimated genetic effects among genome-wide significant associations.

This highlights the importance of considering allele frequency and statistical ascertainment when interpreting GWAS effect sizes.

### 2. Schizophrenia-Associated Variants Overlap Regulatory DNA

A subset of representative variants overlapped genomic regions associated with chromatin accessibility and active regulatory elements.

These variants represent potential candidates for further functional investigation.

### 3. Lower-Frequency Variants Show Higher Descriptive Regulatory Enrichment

Across both DNase-seq and H3K27ac annotations, lower-frequency variants showed higher observed regulatory overlap percentages than common variants.

However, small sample sizes and non-significant statistical tests prevent definitive conclusions.

### 4. Regulatory Annotation Adds Functional Context to GWAS

Integrating GWAS association statistics with epigenomic annotations provides additional biological context beyond statistical significance alone.

Regulatory overlap can help prioritize associated genomic regions for future investigation, although it does not establish causal regulatory activity.

---

## Limitations & Extensions

- The GWAS dataset primarily contains common and lower-frequency variants rather than truly rare variants.
- Genome-wide significance filtering introduces ascertainment effects in the relationship between MAF and effect size.
- Fixed genomic windows provide a distance-based approximation rather than formal LD-based clumping.
- Representative SNPs may tag causal variants located elsewhere within associated genomic regions.
- SK-N-SH neuroblastoma cells provide a neuronal-model system but do not fully represent human brain tissue.
- Restriction to a shared effect-size range reduces confounding but does not eliminate it.
- The random genomic background does not explicitly match variants by MAF, LD structure, or other genomic properties.
- Limited regulatory overlap counts reduce statistical power.

Future extensions include:

- Formal LD-based clumping and proxy SNP identification.
- Statistical fine-mapping of schizophrenia-associated loci.
- MAF- and LD-matched background SNP sampling.
- Brain tissue and cell-type-specific regulatory annotations.
- Integration with brain eQTL datasets.
- Variant-to-gene mapping and functional pathway enrichment.

---

## Technical Stack

| Tool / Resource | Application |
|---|---|
| Bash / Unix | Data processing and pipeline execution |
| AWK | Variant filtering, MAF calculation, genomic window selection |
| wget | Public dataset acquisition |
| gzip / zcat | Compressed genomic data processing |
| BEDTools v2.31.1 | Genomic interval intersection and randomization |
| R | Statistical analysis and visualization |
| Base R graphics | Scientific figure generation |
| Fisher's exact test | Regulatory overlap comparison |
| Empirical randomization | Regulatory enrichment analysis |
| PGC | Schizophrenia GWAS summary statistics |
| ENCODE | Regulatory genomic annotations |
| UCSC Genome Browser | Genome reference and regulatory datasets |
| NCBI GEO | H3K27ac dataset acquisition |
| CoCalc | Computational environment |

---

## Repository Structure

Recommended organization:

    schizophrenia_GWAS/
    ├── data/
    │   └── ENCODE/
    ├── scripts/
    │   ├── plot_maf_beta.R
    │   ├── plot_overlap.R
    │   ├── summarize_background.R
    │   └── plot_enrichment.R
    ├── results/
    │   ├── significant_variants.tsv
    │   ├── significant_with_maf.tsv
    │   ├── low_frequency_clusters.tsv
    │   ├── low_frequency_lead_snps.tsv
    │   ├── shared_effect_variants.tsv
    │   ├── window_representatives.tsv
    │   ├── window_representatives.bed
    │   ├── regulatory_overlap_summary.csv
    │   ├── regulatory_overlapping_snps.csv
    │   ├── random_background.tsv
    │   └── background_enrichment_summary.csv
    ├── figures/
    │   ├── maf_vs_effect_size.png
    │   ├── regulatory_overlap.png
    │   └── regulatory_enrichment.png
    └── README.md

### Key Output Files

| Output | Description |
|---|---|
| significant_variants.tsv | Genome-wide significant schizophrenia-associated variants |
| significant_with_maf.tsv | Variants with calculated MAF and absolute BETA |
| shared_effect_variants.tsv | Variants restricted to a shared effect-size range |
| window_representatives.tsv | Selected representative variants |
| regulatory_overlapping_snps.csv | Variants overlapping regulatory annotations |
| regulatory_overlap_summary.csv | Regulatory overlap summary |
| random_background.tsv | Random-background overlap counts |
| background_enrichment_summary.csv | Fold enrichment and empirical P-values |

---

## How to Reproduce

The analysis was performed in a Linux-based CoCalc environment using Bash, BEDTools, and R.

1. Download the PGC schizophrenia GWAS summary statistics.
2. Download the hg19 ENCODE DNase-seq and H3K27ac annotations.
3. Execute the Bash preprocessing commands to generate significant variants, representative SNPs, and BED files.
4. Perform regulatory interval intersections using BEDTools.
5. Generate random-background overlap counts.
6. Run the R analysis and visualization scripts:

        Rscript scripts/plot_maf_beta.R
        Rscript scripts/plot_overlap.R
        Rscript scripts/summarize_background.R
        Rscript scripts/plot_enrichment.R

7. Inspect output tables in `results/` and visualization outputs in `figures/`.

### Reproducibility Notes

- Original scripts use the project directory `~/schizophrenia_GWAS/`.
- Input data must be downloaded from the respective public repositories.
- All genomic interval comparisons require compatible hg19 coordinates.
- Random-background results may vary depending on randomization settings.
- The analysis uses GWAS summary statistics rather than individual-level genotype or raw sequencing data.

---

## Integrated Conclusion

This project integrates schizophrenia GWAS summary statistics with chromatin accessibility and histone modification annotations to investigate the regulatory properties of disease-associated genetic variants.

Lower-frequency variants exhibited higher observed regulatory overlap and fold-enrichment estimates than common variants within a shared effect-size range.

However, neither direct regulatory overlap comparisons nor empirical background enrichment tests reached statistical significance.

The findings provide exploratory evidence motivating further investigation of the relationship between allele frequency, genetic effect size, and regulatory genomic context in schizophrenia.

By combining statistical genetics, epigenomic annotation, genomic interval analysis, and statistical testing, this project demonstrates a computational framework for moving beyond GWAS association signals toward functional interpretation of complex disease-associated genetic variation.

---

## References

1. Trubetskoy, V., et al. (2022). Mapping genomic loci implicates genes and synaptic biology in schizophrenia. Nature, 604, 502–508.
   https://doi.org/10.1038/s41586-022-04434-5

2. Psychiatric Genomics Consortium — Schizophrenia GWAS Summary Statistics.
   https://doi.org/10.6084/m9.figshare.19426775

3. ENCODE Project.
   https://www.encodeproject.org/

4. UCSC Genome Browser.
   https://genome.ucsc.edu/

5. NCBI Gene Expression Omnibus — GSM2534162.
   https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSM2534162

6. BEDTools.
   https://bedtools.readthedocs.io/

---

## Author

**Karen Mathews**

MCS, Chemical Sciences

University of Pennsylvania
