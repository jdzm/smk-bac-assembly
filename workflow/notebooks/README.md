# Notebooks Directory

This directory contains Jupyter notebooks for exploratory analysis and visualization.

## Usage

Notebooks can be integrated into the workflow using the `notebook` directive:

```smk
rule myrule:
    input: "input.txt"
    output: "output.html"
    notebook: "../notebooks/mynotebook.py.ipynb"
```

## Available Notebooks

Currently empty. Add notebooks as needed for your analysis.

## Guidelines

- Use descriptive names for notebooks
- Include markdown cells documenting the analysis
- Ensure notebooks are self-contained with all dependencies listed
- Test notebooks before committing to repository
