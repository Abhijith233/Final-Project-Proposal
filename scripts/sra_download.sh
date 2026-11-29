#!/bin/bash
#SBATCH --account=PAS3493
#SBATCH --cpus-per-task=4
#SBATCH --time=1:00:00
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

# Initial logging
echo "Starting script sra_download.sh"
date
echo "Run accession:            $accession"
echo "Output dir:               $outdir"
echo

# Create the output dir if needed
mkdir -p "$outdir"

# Step 1: Download the data in NCBI's own format
apptainer exec "$SRATOOLS_CONTAINER" prefetch "$accession"

# Step 2: Convert the data to FASTQ files
# (Use --split-files to get separate files for forward and reverse reads)
apptainer exec "$SRATOOLS_CONTAINER" fasterq-dump \
    --split-files --threads 4 --outdir "$outdir" "$accession"

# Compress the FASTQ files
gzip "$outdir"/"$accession"*.fastq

# Final logging
echo
echo "Successfully finished script sra_download.sh"
date