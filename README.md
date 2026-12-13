# RNA-seq analysis of chicken host gene expression after Newcastle Disease Virus (NDV) Infection

## Project description

This project aims to analyze changes in host gene expression in chicken HD11 cells following Newcastle disease virus (NDV) infection using publicly available RNA-seq data. The project involves sequencing read quality assessment, trimming, alignment to the chicken reference genome, transcript quantification and differential gene expression analysis.

## Dataset

The publicly available RNA-seq dataset was obtained from the NCBI.

-   GEO accession: GSE325611

-   BioProject accession: PRJNA1441341

-   Organism: Gallus gallus

-   Sequencing platform: DNBSEQ-T7

-   Number of samples: 6

-   Experimental groups: NDV-infected (n = 3) and mock-infected (n = 3)

## Reference genome

The chicken reference genome selected for this project is the NCBI RefSeq assembly GCF_016699485.2 (bGalGal1.mat.broiler.GRCg7b). The genomic sequence, GTF annotation, GFF3 annotation and transcript sequences were obtained using NCBI Datasets.

## Analysis workflow

1.  Download raw sequencing data using SRA Toolkit.

2.  Download the chicken reference genome and annotation files using NCBI Datasets.

3.  Assess raw read quality using FastQC.

4.  Perform read trimming and post trimming quality assessment using Trim Galore.

5.  Generate a reference genome index using STAR.

6.  Align trimmed sequencing reads to the chicken reference genome using STAR.

7.  Quantify transcript expression using Salmon.

8.  Summarize quality assessment and processing reports using MultiQC.

9.  Perform differential gene expression analysis and visualization using R and Quarto.

## Repository organization

-   `scripts/`: Bash scripts for data acquisition and RNA-seq processing.

-   `doc/`: Project proposal, progress report, and metadata.

-   `doc/metadata/`: Sample and reference genome information.

-   `data/fastq/`: Raw sequencing data.

-   `data/reference/`: Reference genome and annotation files.

-   `results/`: Outputs generated during the analysis.

-   `analysis/`: Quarto document for statistical analysis and visualization.

-   `protocol.md`: Step-by-step instructions for reproducing the analysis.

## Current project status

The RNA-seq analysis has been completed for all six samples. Differential gene expression analysis identified 377 significantly differentially expressed genes (adjusted p-value \< 0.05), including 256 upregulated and 121 downregulated genes in NDV-infected cells compared with mock-infected cells. The analysis includes principal component analysis, a volcano plot and a heatmap of the top 30 differentially expressed genes.

## Reproducing the analysis

Detailed instructions for reproducing the complete RNA-seq workflow are provided in `protocol.md`. The differential gene expression analysis is provided in `gene_expression.qmd`. 
The workflow was tested using a clone of Github repository. All workflow stages were successfully intialized and completed without errors.

## Generative AI usage

ChatGPT was used to assist with integrating STAR alignment outputs into Salmon for transcript quantification, implementing tximport for gene-level quantification and generating a heatmap to visualize differentially expressed genes. The scripts to download SRA, STAR genome indexing and alignment were modified using suggestions from ChatGPT.