#!/usr/bin/env python3
"""
Parse PGAP taxcheck ANI reports and create a summary table.

This script reads ANI taxcheck report files and extracts:
- Sample name
- Best match organism
- Status (CONFIRMED/NOT_CONFIRMED)
- Confidence level
- Top 3 ANI hits with organism names and ANI scores
"""

import sys
import re
from pathlib import Path
import pandas as pd # type: ignore

def parse_taxcheck_report(filepath):
    """
    Parse a PGAP taxcheck ANI report and extract key information.

    Args:
        filepath (str): Path to the ani-tax-report.txt file

    Returns:
        dict: Dictionary containing parsed taxcheck metrics
    """
    metrics = {}

    try:
        with open(filepath, 'r') as f:
            content = f.read()

        # Extract sample name from filename
        filename = Path(filepath).name
        # Pattern: {sample}.ani-tax-report.txt
        match = re.search(r'(.+)\.ani-tax-report\.txt$', filename)
        if match:
            metrics['Sample'] = match.group(1)
        else:
            metrics['Sample'] = Path(filepath).stem

        # Extract Best match
        best_match_match = re.search(r'Best match:\s*([^\n]+)', content)
        if best_match_match:
            best_match_line = best_match_match.group(1).strip()
            # Extract just the organism name without taxid info
            org_name = re.sub(r'\s*\(taxid.*\)', '', best_match_line)
            metrics['Best_Match'] = org_name
        else:
            metrics['Best_Match'] = 'Unknown'

        # Extract Status
        status_match = re.search(r'Status:\s*(\w+)', content)
        if status_match:
            metrics['Status'] = status_match.group(1)
        else:
            metrics['Status'] = 'Unknown'

        # Extract Confidence
        confidence_match = re.search(r'Confidence:\s*(\w+)', content)
        if confidence_match:
            metrics['Confidence'] = confidence_match.group(1)
        else:
            metrics['Confidence'] = 'Unknown'

        # Extract top 3 ANI hits from the table
        # Table format: ANI score, coverage, NewSeq, CntmSeq, Assembly, Flg, Organism, (accession, name)
        # Find the table header first
        table_start = content.find('ANI     (Coverages)')
        if table_start != -1:
            table_content = content[table_start:]
            # Skip the header and separator lines
            lines = table_content.split('\n')[2:]  # Skip "ANI     (Coverages)" and "---"
            
            hit_count = 0
            for line in lines:
                if hit_count >= 3:
                    break
                
                # Skip empty lines
                if not line.strip():
                    continue
                
                # Parse the table line
                # Pattern: ANI value at start, then extract organism name before (GCA or (GCF
                ani_match = re.match(r'\s*(\d+\.\d+)\s+', line)
                if ani_match:
                    ani_value = float(ani_match.group(1))
                    
                    # Extract organism name - everything between last 3-digit flag and (GCA
                    # Looking for pattern: space + single char flag + space + organism name + space + (GCA
                    org_match = re.search(r'\s[A-Z]?\s+([A-Za-z][\w\s\.]+?)\s+\(GC[AF]', line)
                    if org_match:
                        organism = org_match.group(1).strip()
                        # Remove trailing numbers if present
                        organism = re.sub(r'\s+\d+$', '', organism)
                        hit_count += 1
                        metrics[f'Hit_{hit_count}_Organism'] = organism
                        metrics[f'Hit_{hit_count}_ANI'] = ani_value

    except Exception as e:
        print(f"Error parsing {filepath}: {e}", file=sys.stderr)
        return None

    return metrics

def main():
    # Get input files from snakemake
    input_files = snakemake.input.reports # type: ignore
    output_file = snakemake.output.summary_table # type: ignore

    # Parse all report files
    all_metrics = []
    for filepath in input_files:
        metrics = parse_taxcheck_report(filepath)
        if metrics:
            all_metrics.append(metrics)

    if not all_metrics:
        print("No taxcheck reports could be parsed", file=sys.stderr)
        sys.exit(1)

    # Create DataFrame and sort by sample name
    df = pd.DataFrame(all_metrics)
    df = df.sort_values('Sample')

    # Reorder columns for better readability
    column_order = [
        'Sample', 'Best_Match', 'Status', 'Confidence',
        'Hit_1_Organism', 'Hit_1_ANI',
        'Hit_2_Organism', 'Hit_2_ANI',
        'Hit_3_Organism', 'Hit_3_ANI'
    ]

    # Only include columns that exist in the data
    existing_columns = [col for col in column_order if col in df.columns]
    df = df[existing_columns]

    # Save to TSV
    df.to_csv(output_file, sep='\t', index=False)
    print(f"Taxcheck summary table saved to {output_file}")

if __name__ == "__main__":
    main()
