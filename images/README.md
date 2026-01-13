# Images Directory

This directory contains images and visualizations for the workflow documentation.

## Contents

- `rulegraph.svg`: DAG visualization of the workflow

Generate the rule graph with:
```bash
cd workflow
snakemake --forceall --rulegraph | dot -Tpng > ../images/rulegraph.png
```
