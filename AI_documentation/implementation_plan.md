# AI-Assisted Implementation Plan

*Finalized after execution of the analysis workflow*

## 1. AI Assistance

I used AI assistance throughout the development of this project, particularly for drafting and refining analysis scripts, organizing the GitHub repository, establishing file paths, troubleshooting code, reviewing computational outputs, and preparing documentation.

AI contributed substantially to the code and repository organization. I reviewed the generated code, evaluated suggestions against the assignment requirements and available data, and checked that the implementation reflected the analysis I intended to perform.

## 2. My Methodological Decisions

I remained responsible for the analytical direction and final methodological choices.

In response to instructor feedback, I introduced a shared absolute BETA (|BETA|) interval to improve comparability between the allele-frequency groups. I also used 250-kb genomic windows to reduce redundancy from nearby variants and selected the minimum-P-value representative within each chromosome, window, and group.

I used MAF < 0.05 to define the lower-frequency group, a conventional threshold that provided a clear distinction from common variants. I chose the 250-kb window size as a practical way to reduce local clustering, while recognizing that it does not eliminate linkage disequilibrium or establish independence.

I used the available SK-N-SH ENCODE annotations to examine chromatin accessibility through DNase-seq and active regulatory chromatin through H3K27ac. I recognize that this cell-line model cannot represent all regulatory activity in human brain tissue.

I considered a 19-cluster approach and a four-group allele-frequency/effect-size quartile design but did not retain them. The lower-frequency/low-effect group in the four-group design contained no variants, making that comparison unsuitable for the available data.

## 3. Implementation and Verification

AI assistance was used to draft and refine much of the script code and repository organization. I executed the commands, reviewed the scripts, checked the outputs, and evaluated whether the implementation matched the intended analysis.

I tested the scripts in the cloned GitHub repository and checked the required input files, output files, and execution sequence.

During reproducibility checks, I identified differences between previously saved and regenerated random-background results. I compared the input files, script versions, checksums, and available software version. Since the earlier BEDTools version could not be established, I retained the regenerated results from the current environment and documented the discrepancy.

I also identified and documented implementation limitations, including the use of predefined observed overlap counts in the plotting script, rather than presenting those values as independently recalculated.

## 4. Responsibility for the Final Work

I was responsible for evaluating AI-generated code and suggestions, deciding which implementation choices were appropriate, executing and checking the analysis, and interpreting the results.

AI assistance supported the coding and documentation process, but the final methodological decisions, verification of the implementation, and scientific conclusions are my responsibility.
