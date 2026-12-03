#!/bin/bash
#SBATCH --account=PAS3493
#SBATCH --cpus-per-task=4
#SBATCH --time=4:00:00
#SBATCH --output=slurm-sra_download-%j.out
#SBATCH --mail-type=FAIL
set -euo pipefail

# Download the FASTQ files for one SRA run (sample)
# Usage: sbatch scripts/sra_download.sh <run accession> <output dir>

# Constants
SRATOOLS_CONTAINER=oras://community.wave.seqera.io/library/sra-tools:3.4.1--c9eb93771eedd04e

# Copy the placeholder variables
accession="$1"
outdir="$2"

# Define SRA directory
sra_dir=data/sra

# Initial logging
echo "Starting script sra_download.sh"
date
echo "Run accession:            $accession"
echo "Output dir:               $outdir"
echo

# Create the output dir if needed
mkdir -p "$outdir" "$sra_dir"

# Step 1: Download the data in NCBI's own format
apptainer exec "$SRATOOLS_CONTAINER" prefetch \
    --output-directory "$sra_dir"/"$accession" \
    "$accession"

# Step 2: Convert the data to FASTQ files
# (Use --split-files to get separate files for forward and reverse reads)
apptainer exec "$SRATOOLS_CONTAINER" fasterq-dump \
    --split-files \
    --threads 4 \
    --outdir "$outdir" \
    "$sra_dir"/"$accession"/"$accession".sra

# Rename the FASTQ files
mv "$outdir"/"${accession}_1.fastq" \
    "$outdir"/"${accession}_R1.fastq"

mv "$outdir"/"${accession}_2.fastq" \
    "$outdir"/"${accession}_R2.fastq"

# Compress the FASTQ files
gzip "$outdir"/"${accession}_R1.fastq"
gzip "$outdir"/"${accession}_R2.fastq"

# Final logging
echo
echo "Successfully finished script sra_download.sh"
date
