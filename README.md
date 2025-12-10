# smk-bac-assembly
---
Welcome to the assembler. This repo deals with datasets coming from University of Bern [NGSP](https://www.ngs.unibe.ch/). In this case we are dealing with PacBio HiFi reads from bacterial genomes. 

Maybe more use-cases will be added in the future but for now we do: 
- Sequencing QC
- Genome assembly with Flye
- Assembly QC

To run the workflow just make sure you have mamba and conda installed, with snakemake >= v9.14.3. Then cd in to the root of this folder and go go for this command: 
```
snakemake --cores 26 --use-conda --conda-frontend mamba --retries 1
``` 
