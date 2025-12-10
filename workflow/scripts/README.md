# Scripts Directory

This directory contains custom scripts used by the workflow.

## Usage

Scripts should be called from Snakemake rules using the following pattern:

```smk
shell:
    "python ../scripts/myscript.py {input} {output}"
```

or for R scripts:

```smk
shell:
    "Rscript ../scripts/myscript.R {input} {output}"
```

## Adding New Scripts

When adding scripts to this directory:
1. Add appropriate shebang line (e.g., `#!/usr/bin/env python3`)
2. Include docstring explaining purpose and usage
3. Define command-line arguments for input/output files
4. Test thoroughly before integrating into workflow

## Example Script Template

### Python
```python
#!/usr/bin/env python3
"""
Description of what this script does.
"""

import argparse

def main():
    parser = argparse.ArgumentParser(description="Script description")
    parser.add_argument("input", help="Input file path")
    parser.add_argument("output", help="Output file path")
    args = parser.parse_args()
    
    # Your code here
    
if __name__ == "__main__":
    main()
```

### R
```R
#!/usr/bin/env Rscript
# Script description

args <- commandArgs(trailingOnly=TRUE)
input_file <- args[1]
output_file <- args[2]

# Your code here
```
