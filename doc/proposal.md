# RNA-seq analysis of chicken host gene expression after Newcastle Disease Virus (NDV) Infection

## Project Overview

Newcastle disease virus (NDV) is an important poultry pathogen that causes significant economic losses to the poultry industry. Inorder to understand host pathogen interactions and cellular response to viral infections, it is important to see how chicken host cells respond to NDV infections.

The objective of this project is to use publicly available RNA-seq data to analyze changes in host gene expressions following NDV infection.

The major research question is: How NDV infection affects gene expression in chicken HD11 macrophage-like cells when compared to mock?

## Dataset

The project will use publicly available RNA-seq data from NCBI with GEO accession GSE325611.

The dataset has six paired end RNA-seq samples having three mock samples and three NDV infected samples. The sequencing was performed using the DNBSEQ-T7 platform. Raw data are available through Sequence Read Archive (SRA).

## Planned Workflow

1.  **Download RNA-seq Data:** Raw sequencing data needs to be obtained from NCBI. FASTQ files will be stored in the data directory.

2.  **Quality Check of Raw data:** FastQC will be used to assess the quality of the downloaded data. The analysis will be performed using Slurm batch scripts.

3.  **Read Trimming:** Trim Galore will be used to remove adapter sequences and low quality bases. The trimmed files will be stored in results directory.

4.  **Quality Check after Trimming:** FastQC will be used to analyze the quality of trimmed Fastq files.

5.  **Transcript Quantification:** Salmon will be used estimate transcript abundance for each sample using a suitable chicken reference transcriptome.

6.  **MultiQC Summary:** Multiqc will be run after all Fastqc, Trim Galore and Salmon jobs have finished successfully.

7.  **Data Analysis and Visualization:** R and Quarto will be used to summarize and visualize the transcript quantification results.

## Uncertainities

Still uncertain on downloading raw sequences available through SRA, an appropriate chicken reference transcriptome and identifying suitable methods for comparing gene expression. And how R/Quarto can be used for visualizing the results.

## Relevance to My Research Interests

This project aligns with my research interest in poultry virology, pathogenesis and host-pathogen interactions. Analyzing this RNA-seq data will give me practical experience in understanding host responses improving my skills using the tools learned throughout the course. The data I chose here is very much similar to the work I am involved with and this project will strengthen my knowledge in using shell scripting, Slurm jobs, R and Quarto.This experience will be very useful for me in future to analyze RNA-seq data associated with poultry viral infections and molecular virology.