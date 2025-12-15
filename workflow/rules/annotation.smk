rule yaml_template:
    """
    Update templates to create PGAP yaml config files for each run
    """
    input:
        assembly = "{outdir}/assemblies/flye/{sample}/assembly.fasta",
    output:
        meta_yaml = "{outdir}/annotation/{sample}/{sample}.meta.yaml",
        sample_yaml = "{outdir}/annotation/{sample}/{sample}.yaml",
        assembly = "{outdir}/annotation/{sample}/{sample}.assembly.fasta",
    params:
        meta_temp = "../resources/pgap_sample.meta.yaml",
        sample_temp = "../resources/pgap_sample.yaml",
    threads:
        config["pgap"]["threads"]
    benchmark:
        "{outdir}/benchmarks/pgap_yaml_{sample}.tsv"
    log:
        "{outdir}/logs/05_pgap_yaml_{sample}.log"
    shell:
        """
        # Full paths will break PGAP. Copy the assemblies to the outdir
        ASM=$(basename {output.assembly})
        YAMLPATH=$(basename {output.sample_yaml})

        cp {input.assembly} {output.assembly} 2> {log}

        # add the location of the fasta to the template. Also add the location of the sample.yaml to meta (aka submol)
        sed "s+asm_SAMPLE_CONTIG.fasta+$ASM+" {params.meta_temp} > {output.meta_yaml} 2>> {log}
        sed -i "s+SAMPLE_CONTIG.yaml+$YAMLPATH+" {output.meta_yaml} 2>> {log}

        # Add the sample name as strain name in the sample yaml file.
        sed "s+SAMPLE+{wildcards.sample}+" {params.sample_temp} > {output.sample_yaml} 2>> {log}
        """

