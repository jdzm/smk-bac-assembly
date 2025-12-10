# smk-bac-assembly
## Snakemake Bacterial Assembly Workflow

A comprehensive Snakemake workflow for long-read bacterial genome assembly and quality control using PacBio HiFi reads.

## Overview

This workflow automates the complete pipeline for bacterial genome assembly:
1. **QC on raw reads** - NanoPlot generates comprehensive reports on sequencing data
2. **Assembly** - Flye assembler produces high-quality long-read assemblies
3. **Assembly QC** - Seqkit generates assembly statistics and summary reports

## Features

- Modular design with separate rule files for each step
- Conda environment management for reproducibility
- Comprehensive logging and output organization
- Automated sample discovery from CSV file
- Support for batch processing multiple samples

## Requirements

- Snakemake 7.0+
- Conda or Mamba
- PacBio HiFi BAM files with corresponding barcode information

## Installation

1. Clone this repository:
```bash
git clone https://github.com/yourusername/smk-bac-assembly.git
cd smk-bac-assembly
```

2. Install Snakemake (if not already installed):
```bash
conda install -c bioconda snakemake
```

## Configuration

### Sample Setup

1. Prepare a CSV file with your samples and barcodes (stored in `config/samples.csv`):
```
BioSample,Barcode
sample_1,bc2170--bc2170
sample_2,bc2171--bc2171
```

### Config File

Edit `config/config.yaml` to set:
- `bam_dir`: Path to your BAM files
- `outdir`: Output directory for results
- `flye.genome_size`: Approximate genome size for your organism
- Thread and memory allocations for each tool

## Usage

### Dry Run
Test the workflow without executing:
```bash
cd workflow
snakemake -n --cores 1
```

### Full Execution
Run the complete workflow:
```bash
cd workflow
snakemake --cores 32 --use-conda
```

### Generate DAG
Visualize the workflow structure:
```bash
cd workflow
snakemake --dag | dot -Tsvg > ../images/rulegraph.svg
```

## Workflow Steps

### 1. Index BAM Files (`index_bam`)
- Creates samtools index (.bai) files required by NanoPlot
- Index files are marked as temporary and automatically cleaned up

### 2. Quality Control on Raw Reads (`nanoplot_reads_qc`)
- Generates comprehensive sequencing statistics
- Creates visualizations of read quality and length distributions
- Outputs HTML report and tabular statistics

### 3. Prepare FASTQ (`prepare_fastq`)
- Converts BAM files to compressed FASTQ format
- Compressed files are temporary and cleaned after assembly

### 4. Genome Assembly (`flye_assembly`)
- Assembles long reads using Flye de novo assembler
- Produces assembly FASTA, assembly graph (GFA), and statistics

### 5. Assembly QC (`assembly_qc`)
- Extracts quality metrics from assembled genomes
- Uses seqkit to calculate N50, contig count, GC content, etc.

### 6. Summary Report (`assembly_qc_summary`)
- Combines QC metrics from all samples into a single summary table
- Facilitates comparison across all samples

## Output Structure

```
results/
├── qc/
│   ├── sequencing/
│   │   ├── nanoplot_report/       # NanoPlot HTML reports
│   │   ├── nanoplot_stats/        # Read statistics
│   │   └── nanoplot_scatter/      # Quality plots
│   └── assemblies/
│       ├── {sample}_assembly_stats.txt
│       └── assembly_qc_summary.txt
├── assemblies/
│   └── flye/
│       └── {sample}/
│           ├── assembly.fasta
│           ├── assembly_graph.gfa
│           └── assembly_info.txt
└── logs/                           # Execution logs
```

## Testing

Run unit tests:
```bash
cd workflow
snakemake --profile ../.tests/unit
```

## Documentation

- [Contributing Guidelines](CONTRIBUTING.md)
- [Code of Conduct](CODE_OF_CONDUCT.md)

## Tools Used

- **NanoPlot** - Long-read QC and visualization
- **Flye** - Long-read de novo assembly
- **Seqkit** - Sequence toolkit for statistics
- **Samtools** - BAM file manipulation

## Citation

If you use this workflow, please cite the respective tools:

- Flye: Kolmogorov M, et al. Assembly of long, error-prone reads using repeat graphs. Nat Biotechnol. 2019.
- NanoPlot: De Coster W, et al. NanoPlot: visualizing and correcting long reads. Bioinformatics. 2017.
- Seqkit: Shen W, et al. SeqKit: a cross-platform and ultrafast toolkit for FASTA/Q file manipulation. PLoS ONE. 2016.

## License

This project is licensed under the MIT License - see [LICENSE.md](LICENSE.md) for details.

## Support

For issues, questions, or contributions, please use the GitHub Issues page or submit a pull request.

## Acknowledgments

This workflow follows the WorkflowHub best practices for reproducible bioinformatics workflows. 
```
snakemake --cores 26 --use-conda --retries 1
``` 
