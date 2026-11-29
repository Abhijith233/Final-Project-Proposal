#!/bin/bash
#SBATCH --account=PAS3493
#SBATCH --cpus-per-task=4
#SBATCH --time=30
#SBATCH --output=slurm-reference_download-%j.out
#SBATCH --mail-type=FAIL
set -euo pipefail

# Download the reference genome and annotation files from NCBI
# Usage: sbatch scripts/reference_download.sh <genome accession> <output dir>

# Constants
DATASETS_CONTAINER=oras://community.wave.seqera.io/library/ncbi-datasets-cli:18.40.0--2188155c2e5693bc

# Copy the placeholder variables
accession="$1"
outdir="$2"

# Initial logging
echo "# Starting script reference_download.sh"
date
echo "# Genome accession:          $accession"
echo "# Output dir:                $outdir"
echo

# Create the output directory
mkdir -p "$outdir"

# Download the reference genome and annotation files
apptainer exec "$DATASETS_CONTAINER" datasets download genome accession \
    "$accession" \
    --include genome,gtf,rna,gff3 \
    --filename "$outdir"/"$accession".zip

# Extract the downloaded files
unzip "$outdir"/"$accession".zip -d "$outdir"

# Final logging
echo
echo "# NCBI Datasets version:"
apptainer exec "$DATASETS_CONTAINER" datasets --version
echo "# Successfully finished script reference_download.sh"
date
