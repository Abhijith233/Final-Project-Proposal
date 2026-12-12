#!/bin/bash
#SBATCH --account=PAS3493
#SBATCH --cpus-per-task=8
#SBATCH --mem=32G
#SBATCH --time=1:00:00
#SBATCH --output=slurm-star_align-%j.out
#SBATCH --mail-type=FAIL
set -euo pipefail

# Align paired-end RNA-seq reads to a reference genome using STAR
# Usage: sbatch scripts/star_align.sh <R1 FASTQ> <R2 FASTQ> <index dir> <output dir>

# Constants
STAR_CONTAINER=oras://community.wave.seqera.io/library/star_gzip:451d0678f7838024
THREADS=8

# Copy the placeholder variables
fastq_r1="$1"
fastq_r2="$2"
index_dir="$3"
outdir="$4"

# Extract the sample ID from the R1 FASTQ file name
sample_id=$(basename "$fastq_r1" _R1.fastq.gz)

# Initial logging
echo "# Starting script star_align.sh"
date
echo "# Sample ID:                $sample_id"
echo "# Input R1 FASTQ file:      $fastq_r1"
echo "# Input R2 FASTQ file:      $fastq_r2"
echo "# Genome index dir:         $index_dir"
echo "# Output dir:               $outdir"
echo

# Create the output directory
mkdir -p "$outdir"

# Align the trimmed paired-end reads to the reference genome
# Use zcat to decompress the input FASTQ files
# Generate a genome-coordinate BAM file
# Generate transcriptome-coordinate alignments for Salmon
apptainer exec "$STAR_CONTAINER" STAR \
    --runThreadN "$THREADS" \
    --genomeDir "$index_dir" \
    --readFilesIn "$fastq_r1" "$fastq_r2" \
    --readFilesCommand zcat \
    --outSAMtype BAM Unsorted \
    --quantMode TranscriptomeSAM \
    --outFileNamePrefix "$outdir"/"${sample_id}"_

# Final logging
echo
echo "# STAR version:"
apptainer exec "$STAR_CONTAINER" STAR --version
echo "# Successfully finished script star_align.sh"
date
