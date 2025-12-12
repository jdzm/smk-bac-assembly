#!/usr/bin/env python3
"""
Parse BUSCO summary files and create a summary table.

This script reads BUSCO short summary files and extracts key metrics
into a tabular format for easy comparison across samples.
"""

import sys
import re
from pathlib import Path
import pandas as pd # type: ignore

def parse_busco_summary(filepath):
    """
    Parse a BUSCO short summary file and extract key metrics.

    Args:
        filepath (str): Path to the BUSCO summary file

    Returns:
        dict: Dictionary containing parsed BUSCO metrics
    """
    metrics = {}

    try:
        with open(filepath, 'r') as f:
            content = f.read()

        # Extract sample name from filename
        filename = Path(filepath).name
        # Pattern: short_summary.specific.{lineage}.{sample}.txt
        match = re.search(r'short_summary\.specific\.([^.]+)\.(.+)\.txt$', filename)
        if match:
            lineage, sample = match.groups()
            metrics['Sample'] = sample
            metrics['Lineage'] = lineage
        else:
            metrics['Sample'] = Path(filepath).stem
            metrics['Lineage'] = 'unknown'

        # Parse the results line: C:99.5%[S:99.4%,D:0.1%],F:0.2%,M:0.3%,n:2492
        results_match = re.search(r'C:([0-9.]+)%\[S:([0-9.]+)%,D:([0-9.]+)%\],F:([0-9.]+)%,M:([0-9.]+)%,n:(\d+)', content)
        if results_match:
            complete_pct, single_pct, duplicated_pct, fragmented_pct, missing_pct, total = results_match.groups()
            metrics['Complete (%)'] = float(complete_pct)
            metrics['Single-copy (%)'] = float(single_pct)
            metrics['Duplicated (%)'] = float(duplicated_pct)
            metrics['Fragmented (%)'] = float(fragmented_pct)
            metrics['Missing (%)'] = float(missing_pct)
            metrics['Total BUSCOs'] = int(total)

        # Extract the full BUSCO results string
        full_results_match = re.search(r'(C:\d+(?:\.\d+)?%\[S:\d+(?:\.\d+)?%,D:\d+(?:\.\d+)?%\],F:\d+(?:\.\d+)?%,M:\d+(?:\.\d+)?%,n:\d+)', content)
        if full_results_match:
            metrics['BUSCO Results'] = full_results_match.group(1)

        # Parse individual counts
        complete_match = re.search(r'(\d+)\s+Complete BUSCOs', content)
        single_match = re.search(r'(\d+)\s+Complete and single-copy BUSCOs', content)
        duplicated_match = re.search(r'(\d+)\s+Complete and duplicated BUSCOs', content)
        fragmented_match = re.search(r'(\d+)\s+Fragmented BUSCOs', content)
        missing_match = re.search(r'(\d+)\s+Missing BUSCOs', content)

        if complete_match:
            metrics['Complete'] = int(complete_match.group(1))
        if single_match:
            metrics['Single-copy'] = int(single_match.group(1))
        if duplicated_match:
            metrics['Duplicated'] = int(duplicated_match.group(1))
        if fragmented_match:
            metrics['Fragmented'] = int(fragmented_match.group(1))
        if missing_match:
            metrics['Missing'] = int(missing_match.group(1))

        # Parse assembly statistics
        scaffolds_match = re.search(r'(\d+)\s+Number of scaffolds', content)
        contigs_match = re.search(r'(\d+)\s+Number of contigs', content)
        length_match = re.search(r'(\d+)\s+Total length', content)

        if scaffolds_match:
            metrics['Scaffolds'] = int(scaffolds_match.group(1))
        if contigs_match:
            metrics['Contigs'] = int(contigs_match.group(1))
        if length_match:
            metrics['Total length (bp)'] = int(length_match.group(1))

    except Exception as e:
        print(f"Error parsing {filepath}: {e}", file=sys.stderr)
        return None

    return metrics

def main():
    # Get input files from snakemake
    input_files = snakemake.input.summaries # type: ignore
    output_file = snakemake.output.summary_table # type: ignore

    # Parse all summary files
    all_metrics = []
    for filepath in input_files:
        metrics = parse_busco_summary(filepath)
        if metrics:
            all_metrics.append(metrics)

    if not all_metrics:
        print("No BUSCO summaries could be parsed", file=sys.stderr)
        sys.exit(1)

    # Create DataFrame and sort by sample name
    df = pd.DataFrame(all_metrics)
    df = df.sort_values('Sample')

    # Reorder columns for better readability
    column_order = [
        'Sample', 'Lineage', 'BUSCO Results', 'Total BUSCOs',
        'Complete',
        'Single-copy',
        'Duplicated',
        'Fragmented',
        'Missing',
        'Scaffolds', 'Contigs', 'Total length (Mbp)'
    ]

    # Only include columns that exist in the data
    existing_columns = [col for col in column_order if col in df.columns]
    df = df[existing_columns]

    # Save to TSV
    df.to_csv(output_file, sep='\t', index=False)
    print(f"BUSCO summary table saved to {output_file}")

if __name__ == "__main__":
    main()