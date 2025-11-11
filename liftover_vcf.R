#!/usr/bin/env Rscript

# ==============================================================================
# VCF Coordinate Liftover using Nucmer Alignments
#
# lift over vcf coordinates from a scaffold-level assembly to a
# chromosome-level reference assembly using nucmer alignment.
#
# Author: Holden
# Version: 1.0
# ==============================================================================

suppressPackageStartupMessages({
  library(data.table)
  library(dplyr)
  library(readr)
  library(vcfR)
  library(tibble)
  library(optparse)
})

# ==============================================================================
# COMMAND LINE ARGUMENT PARSING

option_list <- list(
  make_option(c("-s", "--sequence-report"), type = "character", default = NULL,
              help = "Path to NCBI sequence report TSV file", metavar = "FILE"),
  make_option(c("-c", "--coords"), type = "character", default = NULL,
              help = "Path to nucmer coords.txt output file", metavar = "FILE"),
  make_option(c("-l", "--scaffold-lengths"), type = "character", default = NULL,
              help = "Path to scaffold lengths file (2-column: scaffold_id, length)", metavar = "FILE"),
  make_option(c("-v", "--vcf"), type = "character", default = NULL,
              help = "Path to input VCF file to liftover", metavar = "FILE"),
  make_option(c("-o", "--output"), type = "character", default = "lifted_over",
              help = "Output prefix for files [default: %default]", metavar = "STRING"),
  make_option(c("-t", "--threshold"), type = "numeric", default = 0.2,
              help = "Minimum proportion of scaffold that must align to chromosome [default: %default]", metavar = "FLOAT"),
  make_option(c("--keep-intermediates"), action = "store_true", default = FALSE,
              help = "Keep intermediate files [default: remove them]"),
  make_option(c("--verbose"), action = "store_true", default = FALSE,
              help = "Print verbose output")
)

opt_parser <- OptionParser(
  usage = "Usage: %prog [options]",
  option_list = option_list,
  description = "\nLifts over VCF coordinates from scaffold-level to chromosome-level assembly using nucmer alignments.\n\nRequired input files:\n  - NCBI sequence report (TSV format)\n  - Nucmer co
ords output file\n  - Scaffold lengths file\n  - Input VCF file\n\nExample:\n  Rscript liftover_vcf.R -s sequence_report.tsv -c coords.txt -l scaffold_lengths.txt -v input.vcf.gz -o my_species\n"
)

opt <- parse_args(opt_parser)

# check required arguments
required_args <- c("sequence-report", "coords", "scaffold-lengths", "vcf")
