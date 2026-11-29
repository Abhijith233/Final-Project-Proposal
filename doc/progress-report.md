# Final Project Progress Report

-   Author: Abhijith Anil

-   Date: 11/29/2026

-   Project: RNA-seq analysis of chicken host gene expression after Newcastle disease virus infection

## 1. Current progress

The project directory has been organized and the sample metadata for six paired-end RNA-seq samples, consisting of three NDV-infected and three mock samples has been collected and documented.

The chicken reference genome GCF_016699485.2 (bGalGal1.mat.broiler.GRCg7b) has been selected.

Five preliminary scripts have been developed using the scripting approaches taught in class. The README and draft protocol have also been prepared.

## 2. Overview of developed and planned scripts

| Script | Purpose | Status |
|------------------------|------------------------|------------------------|
| `sra_download.sh` | Obtain raw sequencing data using SRA Toolkit. | Developed |
| `reference_download.sh` | Download and extract the chicken reference genome and annotation files using NCBI Datasets. | Developed |
| `fastqc.sh` | Assess the quality of raw sequencing reads. | Planned |
| `trimgalore.sh` | Perform read trimming and post-trimming quality assessment. | Adapted from GA5 |
| `star_index.sh` | Generate a STAR index using the chicken reference genome and annotation. | Planned |
| `star_align.sh` | Align trimmed sequencing reads to the chicken reference genome. | Planned |
| `salmon_quant.sh` | Quantify transcript expression for each sample. | Adapted from GA5, further modification will be done |
| `multiqc.sh` | Summarize quality assessment, alignment and quantification reports. | Adapted from GA5 |
| `gene_expression.qmd` | Perform analysis and visualization of gene expression data using R and Quarto. | Planned |

## 3. To-do list

-   Finalize the data acquisition workflow.

-   Download the chicken reference genome and annotation files.

-   Review the storage requirements.

-   Ensure consistent FASTQ file naming throughout the workflow.

-   Develop the FastQC script.

-   Develop the STAR indexing and alignment scripts.

-   Finalize the Salmon quantification workflow.

-   Summarize the processing reports using MultiQC.

-   Develop the R and Quarto document for analysis and visualization.

-   Generate appropriate visualizations, including volcano plots and heatmaps.

-   Interpret the results in the context of the host response to NDV infection.

-   Test the complete workflow and update the protocol and README accordingly.

## 4. Response to project proposal feedback

### Reference genome selection

Following the feedback received on the project proposal, I investigated the available chicken reference genomes and selected the NCBI RefSeq assembly GCF_016699485.2 (GRCg7b).

### Dataset size

The approximate total size of the six paired-end compressed FASTQ datasets is 31 GB.

### Inclusion of STAR

Based on the discussion during the project proposal meeting, I have included STAR in the planned workflow for aligning sequencing reads to the chicken reference genome. Scripts for STAR indexing and alignment will be developed.

### Expected analytical outputs

The original proposal broadly described summarizing and visualizing the transcript quantification results. So I will be including normalized gene expression data, principal component analysis, and differential gene expression results. Volcano plots and heatmaps are planned to visualize differences in gene expression between the NDV infected and mock groups.

### Remaining uncertainties

The integration of STAR with Salmon, transcript to gene level summarization and the selection of appropriate statistical methods for differential gene expression analysis.

These uncertainties will be addressed through further investigation and testing.