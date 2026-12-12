#!/bin/bash
#SBATCH --account=PAS3493
#SBATCH --cpus-per-task=8
#SBATCH --mem=16G
#SBATCH --time=1:00:00
#SBATCH --mail-type=FAIL
#SBATCH --output=slurm-salmon_quant-%j.out

set -euo pipefail

# Quantify transcript expression using STAR transcriptome alignments
# Usage: sbatch scripts/salmon_quant.sh <BAM file> <output dir>

# Constants
SALMON_CONTAINER=oras://community.wave.seqera.io/library/salmon:2.8.0--3c08cbdc1b311e75
THREADS=8

# Copy the placeholder variables
bam="$1"
outdir="$2"

# Extract sample ID
sample_id=$(basename "$bam" _Aligned.toTranscriptome.out.bam)

# Initial logging
echo "# Starting script salmon_quant.sh"
date
echo "# Input BAM:    $bam"
echo "# Sample ID:    $sample_id"
echo "# Output dir:   $outdir"
echo

# Create the output directory
mkdir -p "$outdir"/logs

# Run Salmon in alignment-based mode
apptainer exec "$SALMON_CONTAINER" salmon quant \
    --libType A \
    --alignments "$bam" \
    --threads "$THREADS" \
    --output "$outdir"/"$sample_id"

# Final logging
echo
echo "# Used Salmon version:"
apptainer exec "$SALMON_CONTAINER" salmon --version
echo "# Successfully finished script salmon_quant.sh"
date
