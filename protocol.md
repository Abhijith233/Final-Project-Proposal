# RNA-seq analysis of chicken host gene expression after Newcastle disease virus infection

-   Author: Abhijith Anil

-   Date created: 11/29/2026

-   Date last modified: 12/12/2026

-   This analysis will be run at the Pitzer cluster of the Ohio Supercomputer Center (<https://www.osc.edu>)

-   OSC working dir:

    ```         
    /fs/ess/PAS3493/people/abhijith12/FP
    ```

-   GitHub repository: <https://github.com/Abhijith233/Final-Project-Proposal>

-   Status: Complete

## Prerequisites

-   **Input files**:
    -   RNA-seq data from six samples belonging to NCBI GEO accession GSE325611.
    -   Sample information and SRA run accessions are provided in `doc/metadata/samples.tsv`.
    -   Chicken reference genome and annotation files from NCBI RefSeq assembly GCF_016699485.2.
    -   Reference genome information is provided in `doc/metadata/reference.tsv`.
-   **Software**:
    -   The scripts run programs using Apptainer containers, with links contained inside the scripts.
    -   If running at OSC, no additional software installations are expected for the containerized tools.
    -   If running outside OSC, Apptainer and Slurm are required for the current scripts.
    -   R and Quarto are required for differential gene expression analysis.
    -   The required R packages are here, DESeq2, tximport, pheatmap and tidyverse.
-   Run all code from the working dir listed above.
-   Each Bash script writes a Slurm log file (`slurm-<script>-<jobID>.out`) to the working dir.
-   After the jobs of each step have finished, check the Slurm logs for errors before proceeding to the next step.

## Set up: Set file paths

``` bash
# Input directories:
fastq_dir=data/fastq
ref_dir=data/reference

# Base output directory:
outdir=results
```

## Step 1: Raw sequencing data acquisition

The `scripts/sra_download.sh` script was developed based on the SRA Toolkit example and revised based on the feedback.

The sample accessions are available in `doc/metadata/samples.tsv`.

The SRA files will be downloaded into `data/sra/` using `prefetch` and converted into paired-end FASTQ files using `fasterq-dump`.

The FASTQ files will be renamed using the `_R1` and `_R2` filename conventions, compressed using `gzip`, and stored in `data/fastq/`.

``` bash
# Download the raw sequencing data for one sample
sbatch scripts/sra_download.sh \
    SRR37727303 \
    "$fastq_dir"
```

Repeat the command for each of the remaining samples using the corresponding SRA run accessions provided in `doc/metadata/samples.tsv`.

Wait until all the SRA download jobs have finished (check with `squeue -u $USER`) and check the Slurm logs for errors.

All six samples were successfully downloaded and converted into 12 compressed paired-end FASTQ files, with a total size of approximately 31 GB.

## Step 2: Download the chicken reference genome and annotation files from NCBI

``` bash
# Download the reference genome and annotation files
sbatch scripts/reference_download.sh \
    GCF_016699485.2 \
    "$ref_dir"
```

Wait until the reference download job has finished (check with `squeue -u $USER`) and check the Slurm log for errors.

The downloaded package will contain the genomic FASTA, GTF annotation, GFF3 annotation and RNA FASTA files.

The reference genome and annotation files were successfully downloaded and extracted into `data/reference/`.

## Step 3: Raw read quality assessment with FastQC

FastQC will be used to assess the quality of the raw paired-end sequencing reads before trimming.

The `scripts/fastqc.sh` script was adapted from class materials and modified to support Slurm batch job submission.

``` bash
# Run FastQC for one FASTQ file
sbatch scripts/fastqc.sh \
    data/fastq/SRR37727303_R1.fastq.gz \
    results/fastqc
```

Repeat the command for the remaining FASTQ files.

Wait until all the FastQC jobs have finished and check the Slurm logs for errors.

FastQC successfully generated 12 HTML reports and 12 ZIP archives, which are stored in `results/fastqc/`.

The raw FastQC reports were summarized using MultiQC.

``` bash
sbatch scripts/multiqc.sh results/fastqc results/multiqc_raw
```

Wait until the MultiQC job has finished and check the Slurm log for errors.

The preliminary MultiQC report is stored in `results/multiqc_raw/multiqc_report.html`.

## Step 4: Read trimming with TrimGalore

The `scripts/trimgalore.sh` script was adapted from GA5.

Trim Galore will be used to remove adapters and low-quality bases from paired-end sequencing reads. FastQC will also be used to assess the quality of the trimmed reads.

``` bash
# Define input and output directories
fastq_dir=data/fastq
outdir=results

# Create output directory
mkdir -p "$outdir"/trimgalore

# Run Trim Galore for each sample
for r1_fastq in "$fastq_dir"/*_R1.fastq.gz
do
    r2_fastq="${r1_fastq/_R1/_R2}"
    sbatch scripts/trimgalore.sh \
        "$r1_fastq" \
        "$r2_fastq" \
        "$outdir"/trimgalore
done
```

Wait until all the `trimgalore` jobs have finished (check with `squeue -u $USER`) and check the Slurm logs for errors before moving on to the subsequent steps.

All six samples were successfully processed, generating 12 trimmed FASTQ files along with trimming reports and FastQC reports in `results/trimgalore/`.

## Step 5: Creating a reference genome index with STAR

The `scripts/star_index.sh` script was developed to generate a STAR genome index using the chicken reference genome FASTA and GTF annotation files.

The `sjdbOverhang` parameter was set to 149 based on the original read length of 150 bp. The `genomeSAindexNbases` parameter was set to 13 based on the size of the chicken reference genome and the recommendation provided by STAR.

``` bash
# Define the reference directory
ref_dir=data/reference/ncbi_dataset/data/GCF_016699485.2

# Generate the STAR genome index
sbatch scripts/star_index.sh \
    "$ref_dir"/GCF_016699485.2_bGalGal1.mat.broiler.GRCg7b_genomic.fna \
    "$ref_dir"/genomic.gtf \
    results/star_index
```

Wait until the STAR indexing job has finished and check the Slurm log for errors.

The reference genome index was successfully generated and stored in `results/star_index/`. This index will be used for the alignment of all six samples..

## Step 6: Read alignment with STAR

The `scripts/star_align.sh` script was developed to align trimmed paired-end sequencing reads to the chicken reference genome using the previously generated STAR genome index.

A container containing STAR and gzip was used to enable the decompression of compressed FASTQ files using `zcat`. The transcriptome-coordinate BAM files will be used for subsequent quantification with Salmon.

``` bash
# Align the trimmed reads for each sample
for r1_fastq in results/trimgalore/*_R1.fastq.gz
do
    r2_fastq="${r1_fastq/_R1/_R2}"
    sbatch scripts/star_align.sh \
        "$r1_fastq" \
        "$r2_fastq" \
        results/star_index \
        results/star_align
done
```

Wait until all STAR alignment jobs have finished (check with `squeue -u $USER`) and check the Slurm logs for errors.

All six samples were successfully aligned. The alignment files and alignment statistics are stored in `results/star_align/`.

## Step 7: Transcript expression quantification with Salmon

The `scripts/salmon_quant.sh` script was adapted from GA5 and modified to perform alignment-based transcript quantification.

Salmon uses the transcriptome-coordinate BAM files generated by STAR to quantify transcript expression for each sample

``` bash
# Define input and output directories
bam_dir=results/star_align
outdir=results/salmon

# Create the output directory
mkdir -p "$outdir"

# Run Salmon quantification for each sample
for bam in "$bam_dir"/*_Aligned.toTranscriptome.out.bam
do
    sbatch scripts/salmon_quant.sh \
        "$bam" \
        "$outdir"
done
```

Wait until all the `salmon_quant` jobs have finished and check their Slurm logs for errors.

## Step 8: Summarizing the results of all steps with MultiQC

Only run this step after all preceding quality assessment, trimming, alignment and quantification jobs have finished, since MultiQC scans the entire `results` directory.

``` bash
# Run MultiQC on the entire results directory
indir=results
outdir=results/multiqc

sbatch scripts/multiqc.sh "$indir" "$outdir"
```

Wait until the MultiQC job has finished and check the Slurm log for errors.

MultiQC successfully generated a report summarizing sequencing quality, read trimming, alignment and transcript quantification statistics.

The final MultiQC report is available at `results/multiqc/multiqc_report.html`.

## Step 9: Differential gene expression analysis

Perform gene level quantification and differential gene expression analysis using R in a Quarto document.

Render the Quarto document from the project root.

```         
quarto render analysis/gene_expression.qmd
```

The Quarto document performs transcript-to-gene mapping, gene-level count generation, principal component analysis, differential gene expression analysis and visualization of the results.

The rendered HTML report is available at `analysis/gene_expression.html`.

The following output files are generated in `results/DE/`:

-   `tx2gene.tsv`: Transcript-to-gene mapping.
-   `gene_counts_length_scaled.tsv`: Gene-level count table.
-   `results.tsv`: Differential gene expression results with available adjusted p-values.
-   `dds.rds`: DESeq2 dataset.

The HTML report includes the PCA plot, volcano plot, heatmap and R session information.