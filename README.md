# Nucmer VCF Liftover

Lift over VCF coordinates from scaffold-level assemblies to chromosome-level reference assemblies using nucmer alignments.

## Installation

### Dependencies

**R packages:**
```r
install.packages(c("data.table", "dplyr", "readr", "tibble", "optparse"))
BiocManager::install("vcfR")
```

### Download
```bash
git clone https://github.com/yourusername/nucmer-vcf-liftover.git
cd nucmer-vcf-liftover
chmod +x liftover_vcf.R
```

### Create environment

```bash Create mamba environment
mamba create -n liftover -c conda-forge -c bioconda \
  r-base r-data.table r-dplyr r-readr r-tibble r-optparse \
  bioconductor-vcfr bcftools samtools mummer4
```

# Activate environment
```bash
mamba activate liftover
```

## Usage

### Basic Command
```bash
Rscript liftover_vcf.R \
  -s sequence_report.tsv \
  -c coords.txt \
  -l scaffold_lengths.txt \
  -v input.vcf.gz \
  -o output_prefix
```

### Options

| Flag | Description | Required | Default |
|------|-------------|----------|---------|
| `-s, --sequence-report` | NCBI sequence report TSV | Yes | - |
| `-c, --coords` | Nucmer coords output | Yes | - |
| `-l, --scaffold-lengths` | Scaffold lengths file | Yes | - |
| `-v, --vcf` | Input VCF file | Yes | - |
| `-o, --output` | Output prefix | No | `lifted_over` |
| `-t, --threshold` | Min alignment proportion | No | `0.2` |
| `--keep-intermediates` | Keep intermediate files | No | Remove |
| `--no-sort` | Skip sorting/indexing | No | Sort |
| `--verbose` | Detailed output | No | Quiet |

## Input Files

### 1. Sequence Report
NCBI sequence report from target assembly. Download from Assembly page.

### 2. Nucmer Coords
Generate with:
```bash
nucmer -l 50 -b 400 --threads 20 -p align reference.fna query.fna
delta-filter -1 -l 400 align.delta > align.delta.filt
show-coords -d -c -l -o -r -T align.delta.filt > coords.txt
```

### 3. Scaffold Lengths
Two-column tab-separated file:
```bash
samtools faidx assembly.fna
cut -f1,2 assembly.fna.fai > scaffold_lengths.txt
```

### 4. Input VCF
Standard VCF format. Chromosome names must match scaffold IDs.

## Examples

### Standard liftover
```bash
Rscript liftover_vcf.R \
  -s hooded_crow_report.tsv \
  -c scaffold_to_chr_coords.txt \
  -l scaffold_lengths.txt \
  -v variants.vcf.gz \
  -o HOCR_lifted \
  --verbose
```

### Lower threshold for fragmented assemblies
```bash
Rscript liftover_vcf.R \
  -s report.tsv \
  -c coords.txt \
  -l lengths.txt \
  -v input.vcf.gz \
  -o output \
  -t 0.15
```

### Skip sorting
```bash
Rscript liftover_vcf.R \
  -s report.tsv \
  -c coords.txt \
  -l lengths.txt \
  -v input.vcf.gz \
  -o output \
  --no-sort
```

### Keep all intermediate files
```bash
Rscript liftover_vcf.R \
  -s report.tsv \
  -c coords.txt \
  -l lengths.txt \
  -v input.vcf.gz \
  -o output \
  --keep-intermediates
```

## Output Files

| File | Description |
|------|-------------|
| `{prefix}_lifted.sorted.vcf.gz` | Lifted and sorted VCF |
| `{prefix}_lifted.sorted.vcf.gz.tbi` | Tabix index |
| `{prefix}_scaffold_order.csv` | Scaffold-to-chromosome mapping |
| `{prefix}_processed_alignments.csv` | Detailed alignments (with `--keep-intermediates`) |
| `{prefix}_scaffold_mapping.csv` | Mapping summary (with `--keep-intermediates`) |

## Citation

If you use this tool, please cite:
- MUMmer: Kurtz S, et al. (2004) Genome Res. 14(11):2336-2346
- vcfR: Knaus BJ, Grünwald NJ (2017) Mol Ecol Resour. 17(1):44-53

## License

MIT License

Copyright (c) 2025 Holden

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.

