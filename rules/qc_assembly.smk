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
    log:
        "{outdir}/logs/03_assembly_qc_{sample}.log"
    conda:
        "../envs/seqkit.yaml"
    shell:
        """
        seqkit stats --all --tabular {input.assembly} > {output.stats} 2>{log}
        """
