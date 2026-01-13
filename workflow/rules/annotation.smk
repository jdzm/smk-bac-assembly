rule bakta_annot:
    """
    Run BAKTA for genome annotation of bacterial assemblies.
    Annotates the input assembly FASTA using the BAKTA database.
    """
    input:
        assembly = "{outdir}/assemblies/flye/{sample}/assembly.fasta",
    output:
        tsv = "{outdir}/annotation/bakta/{sample}/{sample}.tsv",
    params:
        output_dir = "{outdir}/annotation/bakta/{sample}",
        prefix = "{sample}",
        db_path = "%s/db-%s" % (config["bakta"]["db_path"], config["bakta"]["db_version"]),
        genus = config["bakta"]["genus"],
    threads:
        config["bakta"]["threads"]
    resources:
        mem_mb = config["bakta"]["memory_gb"] * 1024,
    benchmark:
        "{outdir}/benchmarks/06_annotation/bakta_annot_{sample}.tsv"
    log:
        "{outdir}/logs/06_annotation/bakta_annot_{sample}.log"
    conda:
        "../envs/bakta.yaml"
    shell:
        """      
        bakta \
            --db {params.db_path} \
            --output {params.output_dir} \
            --prefix {params.prefix} \
            --threads {threads} \
            --genus "{params.genus}" --force \
            {input.assembly} \
            > {log} 2>&1
        """


rule amr_summary:
    """
    Extract AMR (Antimicrobial Resistance) genes from BAKTA annotation TSV.
    Filters for NCBIProtein and NCBIFam entries and creates summary table.
    """
    input:
        tsv = "{outdir}/annotation/bakta/{sample}/{sample}.tsv",
    output:
        amr_summary = "{outdir}/annotation/bakta/{sample}/{sample}_amr_summary.tsv",
    params:
        sample = "{sample}",
    benchmark:
        "{outdir}/benchmarks/06_annotation/amr_summary_{sample}.tsv"
    log:
        "{outdir}/logs/06_annotation/amr_summary_{sample}.log"
    shell:
        """
        grep -E "NCBIProtein|NCBIFam" {input.tsv} | \
        awk -v var="{params.sample}" -F'\t' 'BEGIN {{OFS = FS}} {{print var,$1,$7,$8}}' \
        > {output.amr_summary} 2> {log}
        """


