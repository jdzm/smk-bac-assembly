#!/usr/bin/env python3
"""
Analyze Snakemake benchmark results.
Aggregates and summarizes performance metrics from all rules.
"""

import pandas as pd
import argparse
from pathlib import Path
import sys

def main():
    parser = argparse.ArgumentParser(
        description="Analyze Snakemake benchmark results"
    )
    parser.add_argument(
        "benchmark_dir",
        help="Directory containing benchmark .tsv files"
    )
    parser.add_argument(
        "-o", "--output",
        help="Output file for summary (default: stdout)"
    )
    args = parser.parse_args()
    
    benchmark_dir = Path(args.benchmark_dir)
    if not benchmark_dir.exists():
        print(f"Error: Benchmark directory not found: {benchmark_dir}", file=sys.stderr)
        sys.exit(1)
    
    # Find all benchmark files
    benchmark_files = sorted(benchmark_dir.glob("*.tsv"))
    if not benchmark_files:
        print(f"No benchmark files found in {benchmark_dir}", file=sys.stderr)
        sys.exit(1)
    
    # Read and combine all benchmarks
    data = []
    for bench_file in benchmark_files:
        try:
            df = pd.read_csv(bench_file, sep="\t")
            df['rule'] = bench_file.stem
            data.append(df)
        except Exception as e:
            print(f"Warning: Could not read {bench_file}: {e}", file=sys.stderr)
    
    if not data:
        print("No valid benchmark data found", file=sys.stderr)
        sys.exit(1)
    
    combined = pd.concat(data, ignore_index=True)
    
    # Calculate summary statistics
    summary = combined.groupby('rule').agg({
        's': ['min', 'max', 'mean', 'std'],
        'h:m:s': 'first',
        'max_rss': ['min', 'max', 'mean'],
        'max_vms': ['min', 'max', 'mean'],
        'max_uss': ['min', 'max', 'mean'],
        'io_in': ['sum'],
        'io_out': ['sum'],
    }).round(2)
    
    # Flatten column names
    summary.columns = ['_'.join(col).strip() for col in summary.columns.values]

    # Reset index so 'rule' becomes a regular column and is included in output header
    summary = summary.reset_index()

    output = args.output
    if output:
        # Write CSV with header line naming each column
        summary.to_csv(output, index=False)
        print(f"Summary written to {output}")
    else:
        # Print header line explicitly, then rows
        print("\n=== Benchmark Summary ===\n")
        # Header
        print('\t'.join(summary.columns))
        # Rows
        for _, row in summary.iterrows():
            print('\t'.join(map(str, row.values)))
        print("\n")
        print("Legend:")
        print("  s: runtime in seconds")
        print("  max_rss: maximum resident set size (memory)")
        print("  max_vms: maximum virtual memory size")
        print("  max_uss: maximum unique set size")
        print("  io_in: bytes read from disk")
        print("  io_out: bytes written to disk")

if __name__ == "__main__":
    main()
