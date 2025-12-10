import pandas as pd
from pathlib import Path

# Configuration
configfile: "config.yaml"

# Read the barcode-to-sample mapping from CSV
samples_df = pd.read_csv(config["samples_csv"])
SAMPLES = samples_df["BioSample"].tolist()
BARCODES = samples_df["Barcode"].tolist()

# Create a mapping from sample to barcode
SAMPLE_TO_BARCODE = dict(zip(samples_df["BioSample"], samples_df["Barcode"]))

print(f"Found {len(SAMPLES)} samples in {config['samples_csv']}")
print(f"Samples: {SAMPLES}")

# Define all target outputs
rule all:
    input:
        # QC reports for raw reads
        expand("{outdir}/qc/reads/{sample}_reads_qc_report.html", 
               sample=SAMPLES, outdir=config["outdir"]),
        # Assembled genomes
        expand("{outdir}/assembly/{sample}/assembly.fasta", 
               sample=SAMPLES, outdir=config["outdir"]),
        # Assembly QC reports
        expand("{outdir}/qc/assembly/{sample}_assembly_stats.txt", 
               sample=SAMPLES, outdir=config["outdir"]),

# Include rule files
include: "rules/qc_reads.smk"
include: "rules/assembly.smk"
include: "rules/qc_assembly.smk"
