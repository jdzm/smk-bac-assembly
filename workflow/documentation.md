# Workflow Documentation
## Architecture
This workflow is structured following the WorkflowHub best practices for reproducible bioinformatics workflows.

### Directory Structure
```
workflow/
├── Snakefile              # Main workflow file
├── rules/                 # Rule definitions
│   ├── qc_reads.smk      # Raw sequencing QC rules (NanoPlot)
│   ├── assembly.smk      # Genome assembly rules (Flye)
│   ├── qc_assembly.smk   # Assembly QC and summary rules
│   ├── completeness.smk  # Completeness assessment (BUSCO)
│   └── annotation.smk    # Annotation rules (PGAP, Bakta)
├── envs/                  # Conda environment files
│   ├── qc.yaml          # NanoPlot, samtools
│   ├── flye.yaml        # Flye assembler
│   ├── seqkit.yaml      # Seqkit for assembly stats
│   └── bakta.yaml       # Bakta genome annotation
├── scripts/               # Analysis scripts (Python, R, etc.)
│   ├── busco_summary.py
│   └── taxcheck_summary.py
├── notebooks/             # Jupyter notebooks for exploration
└── report/                # RMarkdown reports and visualizations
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

#### BUSCO
- **threads**: Number of threads (default: 8)
- **memory_gb**: Memory allocation in GB (default: 32)
- **lineage**: BUSCO lineage database (default: aeromonas_odb12)
- **docker_image**: Docker image for BUSCO (default: ezlabgva/busco:v6.0.0_cv1)

#### PGAP
- **threads**: Number of threads (default: 6)
- **memory_gb**: Memory allocation in GB (default: 5)
- **pgap_exec**: Path to PGAP executable
- **version**: PGAP version

#### Bakta
- **threads**: Number of threads (default: 4)
- **memory_gb**: Memory allocation in GB (default: 8)
- **db_path**: Path to Bakta database (user must set this)
- **genus**: Genus for annotation hints (optional)
- **species**: Species for annotation hints (optional)
- **strain**: Strain for annotation hints (optional)
- **plasmid**: Plasmid identifier (optional)

### Logging

All tool outputs are captured in `results/logs/`:
- `01_qc_reads/nanoplot_reads_qc_*.log`: NanoPlot execution logs
- `02_assembly/flye_assembly_*.log`: Flye assembly logs
- `03_qc_assembly/assembly_qc_*.log`: Assembly statistics logs
- `04_completeness/busco_*.log`: BUSCO completeness logs
- `05_pgap/pgap_taxcheck_*.log`: PGAP taxonomic validation logs
- `06_annotation/bakta_annot_*.log`: Bakta annotation logs
- `06_annotation/amr_summary_*.log`: AMR summary extraction logs

## Output Files
### Sequencing QC Outputs

Located in `results/qc/sequencing/`:
- **nanoplot/report/*.html**: Interactive HTML reports
- **nanoplot/stats/*.txt**: Tabular statistics
- **nanoplot/scatter/*.png**: Quality vs length scatter plots
- **nanoplot/nanoplot_qc_summary.tsv**: Aggregated QC summary across samples

### Assembly Outputs
Located in `results/assemblies/flye/{sample}/`:
- **assembly.fasta**: Final assembled genome
- **assembly_graph.gfa**: Assembly graph in GFA format
- **assembly_info.txt**: Assembly statistics from Flye

### Assembly QC Outputs
Located in `results/qc/assemblies/`:
- **{sample}_assembly_stats.txt**: Per-sample statistics
- **assembly_qc_summary.txt**: Aggregated summary table

### Completeness Assessment Outputs
Located in `results/completeness/`:
- **busco/{sample}/short_summary.txt**: BUSCO completeness report per sample
- **busco/busco_summary_{lineage}.tsv**: BUSCO summary across all samples

### Annotation Outputs
Located in `results/annotation/`:
- **bakta/{sample}/{sample}.tsv**: Main annotation feature table (TSV format)
- **bakta/{sample}/{sample}.gbk**: GenBank file
- **bakta/{sample}/{sample}.faa**: Protein sequences
- **bakta/{sample}/{sample}.fna**: Nucleotide sequences
- **bakta/{sample}/{sample}_amr_summary.tsv**: AMR genes summary table

- **bakta/{sample}/{sample}.txt**: Summary statistics
- **taxcheck/{sample}.ani-tax-report.txt**: PGAP taxonomic validation report
- **taxcheck/taxcheck_summary.tsv**: Taxonomic validation summary across samples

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
   - Use `--use-conda conda` flags

4. **BUSCO Docker issues**
   - Ensure Docker is running
   - Check Docker image availability: `docker pull ezlabgva/busco:v6.0.0_cv1`

5. **Bakta database not configured**
   - Download Bakta database: `bakta_db download --output /path/to/db`
   - Set `bakta.db_path` in config.yaml

6. **PGAP execution issues**
   - Verify PGAP is installed and `pgap.pgap_exec` is correct
   - Check PGAP version compatibility

7. **Temporary file cleanup issues**
   - Check disk space for temporary files
   - Verify write permissions in output directories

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
- [BUSCO Documentation](https://busco.ezlab.org/)
- [PGAP Documentation](https://github.com/ncbi/pgap)
- [Bakta Documentation](https://github.com/oschwengers/bakta)
