import pandas as pd
from pathlib import Path

# Configuration
configfile: "config.yaml"

# Read the barcode-to-sample mapping from CSV
samples_df = pd.read_csv(config["samples_csv"])
SAMPLES = samples_df["BioSample"].tolist()

# Extract the first barcode from the range (e.g., "bc2170--bc2170" -> "bc2170")
samples_df["BarcodeSimple"] = samples_df["Barcode"].str.split("--").str[0]

# Create a mapping from sample to barcode
SAMPLE_TO_BARCODE = dict(zip(samples_df["BioSample"], samples_df["BarcodeSimple"]))

print(f"Found {len(SAMPLES)} samples in {config['samples_csv']}")
print(f"Samples: {SAMPLES}")

# Define all target outputs
rule all:
    input:
        # QC reports for raw reads
        expand("{outdir}/qc/sequencing/nanoplot_report/{sample}_reads_qc_report.html", 
               sample=SAMPLES, outdir=config["outdir"]),
        # Assembled genomes
        expand("{outdir}/assemblies/flye/{sample}/assembly.fasta", 
               sample=SAMPLES, outdir=config["outdir"]),
        # Assembly QC reports
        expand("{outdir}/qc/assemblies/{sample}_assembly_stats.txt", 
               sample=SAMPLES, outdir=config["outdir"]),
        # Assembly QC summary
        "{outdir}/qc/assemblies/assembly_qc_summary.txt".format(outdir=config["outdir"]),

# Include rule files
include: "rules/qc_reads.smk"
include: "rules/assembly.smk"
include: "rules/qc_assembly.smk"
