#!/bin/bash
#SBATCH --account=PAS3493
#SBATCH --cpus-per-task=8
#SBATCH --mem=32G
#SBATCH --time=1:00:00
#SBATCH --output=slurm-star_index-%j.out
#SBATCH --mail-type=FAIL
set -euo pipefail

# Generate a reference genome index using STAR
# Usage: sbatch scripts/star_index.sh <genome FASTA> <GTF annotation> <output dir>

# Constants
STAR_CONTAINER=oras://community.wave.seqera.io/library/star:2.7.11b--d61915af03bd3432
THREADS=8
SJDB_OVERHANG=149
GENOME_SA_INDEX_NBASES=13

# Copy the placeholder variables
ref_assembly="$1"
ref_gtf="$2"
outdir="$3"

# Initial logging
echo "# Starting script star_index.sh"
date
echo "# Reference genome:         $ref_assembly"
echo "# GTF annotation:           $ref_gtf"
echo "# Output dir:               $outdir"
echo

# Create the output directory
mkdir -p "$outdir"

# Generate the STAR genome index
# Include splice junctions from the GTF annotation
# Set sjdbOverhang to the original read length minus one
# Set genomeSAindexNbases according to the chicken genome size
apptainer exec "$STAR_CONTAINER" STAR \
    --runMode genomeGenerate \
    --runThreadN "$THREADS" \
    --genomeDir "$outdir" \
    --genomeFastaFiles "$ref_assembly" \
    --sjdbGTFfile "$ref_gtf" \
    --sjdbOverhang "$SJDB_OVERHANG" \
     --genomeSAindexNbases "$GENOME_SA_INDEX_NBASES" \
    --outFileNamePrefix "$outdir"/

# Final logging
echo
echo "# STAR version:"
apptainer exec "$STAR_CONTAINER" STAR --version
echo "# Successfully finished script star_index.sh"
date
