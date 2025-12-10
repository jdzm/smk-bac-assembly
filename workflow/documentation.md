# Workflow Documentation

## Architecture

This workflow is structured following the WorkflowHub best practices for reproducible bioinformatics workflows.

### Directory Structure

```
workflow/
├── Snakefile              # Main workflow file
├── rules/                 # Rule definitions
│   ├── qc_reads.smk      # Raw sequencing QC rules
│   ├── assembly.smk      # Genome assembly rules
│   └── qc_assembly.smk   # Assembly QC and summary rules
├── envs/                  # Conda environment files
│   ├── nanoplot.yaml
│   ├── flye.yaml
│   └── seqkit.yaml
├── scripts/               # Analysis scripts (Python, R, etc.)
├── notebooks/             # Jupyter notebooks for exploration
└── report/                # RMarkdown reports and visualizations
```

## Rule Dependencies

```
index_bam
    └─→ nanoplot_reads_qc
        └─→ (final output: sequencing reports)

prepare_fastq
    └─→ flye_assembly
        └─→ assembly_qc
            └─→ assembly_qc_summary
                └─→ (final output: assembly statistics)
```

## Configuration Parameters

### Input Data (`config.yaml`)

- **samples_csv**: Path to CSV file with BioSample and Barcode columns
- **bam_dir**: Directory containing demultiplexed BAM files

### Tools Configuration

#### NanoPlot
- **threads**: Number of threads (default: 4)
- **memory_gb**: Memory allocation in GB (default: 8)

#### Flye Assembly
- **threads**: Number of threads for assembly (default: 8, recommended: 16-32)
- **memory_gb**: Memory allocation in GB (default: 64)
- **genome_size**: Approximate genome size (e.g., "5m" for 5 Mb)

#### Assembly QC
- **threads**: Number of threads (default: 4)
- **memory_gb**: Memory allocation in GB (default: 8)

## Workflow Execution

### Running Locally

```bash
cd workflow
snakemake --cores 32 --use-conda
```

### Resource Management

The workflow includes resource specifications for each rule:
- Memory requirements scale with attempt numbers (for retry logic)
- Thread counts are configurable per tool
- Temporary files are automatically cleaned up

### Logging

All tool outputs are captured in `results/logs/`:
- `01_nanoplot_*.log`: NanoPlot execution logs
- `02_prepare_fastq_*.log`: FASTQ conversion logs
- `02_flye_*.log`: Flye assembly logs
- `03_assembly_qc_*.log`: Assembly statistics logs

## Output Files

### Sequencing QC Outputs

Located in `results/qc/sequencing/`:
- **nanoplot_report/*.html**: Interactive HTML reports
- **nanoplot_stats/*.txt**: Tabular statistics
- **nanoplot_scatter/*.png**: Quality vs length scatter plots

### Assembly Outputs

Located in `results/assemblies/flye/{sample}/`:
- **assembly.fasta**: Final assembled genome
- **assembly_graph.gfa**: Assembly graph in GFA format
- **assembly_info.txt**: Assembly statistics from Flye

### Assembly QC Outputs

Located in `results/qc/assemblies/`:
- **{sample}_assembly_stats.txt**: Per-sample statistics
- **assembly_qc_summary.txt**: Aggregated summary table

## Troubleshooting

### Common Issues

1. **File not found errors**
   - Verify BAM files exist in `bam_dir`
   - Check CSV file has correct format and paths

2. **Memory errors**
   - Increase `flye.memory_gb` in config.yaml
   - Reduce number of threads if system RAM is limited

3. **Missing conda environments**
   - Ensure conda/mamba is installed
   - Use `--use-conda --conda-frontend conda` flags

4. **Temporary file cleanup issues**
   - Check disk space for temporary files
   - Verify write permissions in output directories

## Performance Optimization

### For Large Genomes (>10 Mb)

- Increase `flye.threads` to 16-32
- Increase `flye.memory_gb` to 128-256
- Consider adjusting `genome_size` parameter

### For Multiple Samples

- Use `--cores` to match available CPU cores
- Monitor memory usage during assembly phase
- Consider running in batches if system memory is limited

## Extensions and Customization

### Adding New Rules

1. Create a new `.smk` file in `rules/`
2. Include it in `Snakefile`: `include: "rules/mynewrule.smk"`
3. Define inputs/outputs following existing conventions

### Adding New Environments

1. Create `.yaml` file in `envs/` with conda dependencies
2. Reference in rule: `conda: "../envs/myenv.yaml"`

### Using Scripts

Place custom scripts in `scripts/` and call them from rules:
```smk
shell:
    "python ../scripts/myscript.py {input} {output}"
```

## References

- [Snakemake Documentation](https://snakemake.readthedocs.io/)
- [WorkflowHub Best Practices](https://about.workflowhub.eu/)
- [Flye Documentation](https://github.com/fenderglass/Flye)
- [NanoPlot Documentation](https://github.com/wdecoster/NanoPlot)
- [Seqkit Documentation](https://bioinf.shenwei.me/seqkit/)
