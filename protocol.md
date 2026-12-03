# RNA-seq analysis of chicken host gene expression after Newcastle disease virus infection

-   Author: Abhijith Anil

-   Date created: 11/29/2026

-   Date last modified: 11/29/2026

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

The `scripts/sra_download.sh` script has been developed based on the SRA Toolkit example.

The sample accessions are available in `doc/metadata/samples.tsv`.

Before running this step, the Slurm resource allocations, temporary storage requirements and output filename conventions will be reviewed.

## Step 2: Download the chicken reference genome and annotation files from NCBI

``` bash
# Download the reference genome and annotation files
sbatch scripts/reference_download.sh \
    GCF_016699485.2 \
    "$ref_dir"
```

Wait until the reference download job has finished (check with `squeue -u $USER`) and check the Slurm log for errors.

The downloaded package will contain the genomic FASTA, GTF annotation, GFF3 annotation and RNA FASTA files.

``` bash
# Define reference file paths
ref_files="$ref_dir"/ncbi_dataset/data/GCF_016699485.2

ref_genome="$ref_files"/GCF_016699485.2_bGalGal1.mat.broiler.GRCg7b_genomic.fna
ref_gtf="$ref_files"/genomic.gtf
ref_gff="$ref_files"/genomic.gff
ref_transcripts="$ref_files"/rna.fna
```

## Step 3: Raw read quality assessment with FastQC

FastQC will be used to assess the quality of the raw paired-end sequencing reads before trimming.

A standalone `scripts/fastqc.sh` script will be developed for this step.

The quality assessment reports will be stored in `results/fastqc/`.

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

## Step 5: Creating a reference genome index with STAR

A STAR index will be generated using the chicken reference genome FASTA and GTF annotation files.

The `scripts/star_index.sh` script will be developed for this step.

The reference genome index will be stored in `results/star_index/`.

## Step 6: Read alignment with STAR

The trimmed paired-end sequencing reads will be aligned to the chicken reference genome using STAR.

The `scripts/star_align.sh` script will be developed for this step.

The alignment outputs and alignment statistics will be stored in `results/star_align/`.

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

-   Finalize and test the data acquisition scripts.
-   Develop the FastQC script.
-   Review input and output filename conventions.
-   Develop STAR indexing and alignment scripts.
-   Develop the R and Quarto analysis.
-   Test the complete workflow and update this protocol.
