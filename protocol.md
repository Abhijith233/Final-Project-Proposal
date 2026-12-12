# RNA-seq analysis of chicken host gene expression after Newcastle disease virus infection

-   Author: Abhijith Anil

-   Date created: 11/29/2026

-   Date last modified: 12/4/2026

-   This analysis will be run at the Pitzer cluster of the Ohio Supercomputer Center (<https://www.osc.edu>)

-   OSC working dir:

    ```         
    /fs/ess/PAS3493/people/abhijith12/FP
    ```

-   GitHub repository: <https://github.com/Abhijith233/Final-Project-Proposal>

-   Status: Draft protocol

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
sbatch scripts/star_index.sh\
"$ref_dir"/GCF_016699485.2_bGalGal1.mat.broiler.GRCg7b_genomic.fna \
    "$ref_dir"/genomic.gtf\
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

The preliminary `scripts/salmon_quant.sh` script was adapted from GA5.

Salmon will be used to quantify transcript expression for each sample.

The following commands represent the current read-based Salmon quantification approach adapted from GA5. This approach requires a separate Salmon transcriptome index.

``` bash
# Define input and output directories
fastq_dir=results/trimgalore
index_dir=results/salmon_index
outdir=results/salmon_quant

# Create the output directory
mkdir -p "$outdir"

# Run Salmon quantification for each sample
for r1_fastq in "$fastq_dir"/*_R1.fastq.gz
do
    r2_fastq="${r1_fastq/_R1/_R2}"

    sbatch scripts/salmon_quant.sh \
        "$r1_fastq" \
        "$r2_fastq" \
        "$index_dir" \
        "$outdir"
done
```

Wait until all the `salmon_quant` jobs have finished and check their Slurm logs for errors before moving on to Step 8.

## Step 8: Summarizing the results of all steps with MultiQC

Only run this step after all preceding quality assessment, trimming, alignment and quantification jobs have finished, since MultiQC scans the entire `results` directory.

``` bash
# Run MultiQC on the entire results directory
indir=results
outdir=results/multiqc

sbatch scripts/multiqc.sh "$indir" "$outdir"
```

Wait until the MultiQC job has finished and check the Slurm log for errors.

The MultiQC HTML report will be used to summarize sequencing quality, read trimming, alignment and transcript quantification statistics.

## Step 9: Differential gene expression analysis using R and Quarto

The Salmon quantification results will be imported into R for gene-level expression analysis.

The planned analyses include:

-   Transcript-to-gene level summarization.
-   Normalization of gene expression data.
-   Differential gene expression analysis between NDV-infected and mock samples.
-   Visualization of differentially expressed genes using volcano plots and heatmaps.

The statistical analysis and visualizations will be documented in `analysis/gene_expression.qmd`.

## Pending workflow development

-   Review Trim galore script.
-   Develop STAR indexing and alignment scripts.
-   Finalize salmon quantification approach.
-   Develop the R and Quarto analysis.
-   Test the complete workflow and update this protocol.