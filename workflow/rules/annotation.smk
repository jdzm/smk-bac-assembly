rule bakta_annot:
    """
    Run BAKTA for genome annotation of bacterial assemblies.
    Annotates the input assembly FASTA using the BAKTA database.
    """
    input:
        assembly = "{outdir}/assemblies/flye/{sample}/assembly.fasta",
    output:
        gff = "{outdir}/annotation/bakta/{sample}/{sample}.gff3",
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

