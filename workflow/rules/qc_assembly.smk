# Rules for QC on finalized assemblies

rule assembly_qc:
    """
    Extract QC metrics from finalized assemblies.
    Uses seqkit to generate basic assembly statistics.
    """
    input:
        assembly = "{outdir}/assemblies/flye/{sample}/assembly.fasta",
    output:
        stats = "{outdir}/qc/assemblies/{sample}_assembly_stats.txt",
    params:
        threads = config["assembly_qc"]["threads"],
    threads:
        config["assembly_qc"]["threads"]
    resources:
        mem_mb = lambda wildcards, attempt: config["assembly_qc"]["memory_gb"] * 1024 * attempt,
    benchmark:
        "{outdir}/benchmarks/03_qc_assembly/assembly_qc_{sample}.tsv"
    log:
        "{outdir}/logs/03_qc_assembly/assembly_qc_{sample}.log"
    conda:
        "../envs/seqkit.yaml"
    shell:
        """
        seqkit stats --all --tabular {input.assembly} > {output.stats} 2>{log}
        """

rule assembly_qc_summary:
    """
    Create a summary report of assembly QC metrics across all samples.
    Combines individual seqkit stats files into a single summary table.
    """
    input:
        stats = expand("{outdir}/qc/assemblies/{sample}_assembly_stats.txt", 
                      sample=SAMPLES, outdir="{outdir}"),
    output:
        summary = "{outdir}/qc/assemblies/assembly_qc_summary.txt",
    benchmark:
        "{outdir}/benchmarks/03_qc_assembly/assembly_qc_summary.tsv"
    log:
        "{outdir}/logs/03_qc_assembly/assembly_qc_summary.log"
    shell:
        """
        # Create header from first file
        head -1 {input.stats[0]} > {output.summary}
        
        # Add sample name column and combine all stats, skipping headers
        for file in {input.stats}; do
            sample=$(basename "$file" _assembly_stats.txt)
            tail -1 "$file" | awk -v sample="$sample" '{{print sample "\t" $0}}' >> {output.summary}
        done
        
        # Insert BioSample column header at the beginning
        sed -i '1s/^/BioSample\t/' {output.summary}
        """
