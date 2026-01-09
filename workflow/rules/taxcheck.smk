rule yaml_template:
    """
    Update templates to create PGAP yaml config files for each run
    """
    input:
        assembly = "{outdir}/assemblies/flye/{sample}/assembly.fasta",
    output:
        meta_yaml = "{outdir}/annotation/pgap/{sample}/{sample}.meta.yaml",
        sample_yaml = "{outdir}/annotation/pgap/{sample}/{sample}.yaml",
        assembly = "{outdir}/annotation/pgap/{sample}/{sample}.assembly.fasta",
    params:
        meta_temp = "../resources/pgap_sample.meta.yaml",
        sample_temp = "../resources/pgap_sample.yaml",
    threads:
        config["pgap"]["threads"]
    benchmark:
        "{outdir}/benchmarks/05_pgap/pgap_yaml_{sample}.tsv"
    log:
        "{outdir}/logs/05_pgap/pgap_yaml_{sample}.log"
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

rule pgap_taxcheck: 
    """
    Run PGAP (Prokaryotic Genome Annotation Pipeline) for taxonomic check of assemblies.
    """
    input:
        meta_yaml = "{outdir}/annotation/pgap/{sample}/{sample}.meta.yaml",
        sample_yaml = "{outdir}/annotation/pgap/{sample}/{sample}.yaml",
    output:
        ani_check = "{outdir}/annotation/taxcheck/{sample}.ani-tax-report.txt",
    params:
        pgap_exec = config["pgap"]["pgap_exec"],
        pgap_version = config["pgap"]["version"],
        pgap_memory = config["pgap"]["memory_gb"],
        rundir_name = "run_taxcheck",
    threads:
        config["pgap"]["threads"]
    benchmark:
        "{outdir}/benchmarks/05_pgap/pgap_taxcheck_{sample}.tsv"
    log:
        "{outdir}/logs/05_pgap/pgap_taxcheck_{sample}.log"
    shell:
        """
        # get full paths
        METAYAML=$(realpath {input.meta_yaml})
        OUTDIR=$(dirname $METAYAML)/{params.rundir_name}
        OUTNAME=$(realpath {output.ani_check})
        LOG=$(realpath {log})
        
        # if {params.rundir_name} exists from a previous run, remove it
        if [ -d $OUTDIR ]; then
            rm -rf $OUTDIR
        fi

        cd $(dirname $METAYAML)
        echo "Running PGAP version {params.pgap_version} for taxonomic check" > $LOG 2>&1

        {params.pgap_exec} \
            --taxcheck-only \
            --no-self-update --no-internet -n \
            -c {threads} -m {params.pgap_memory}g \
            -o {params.rundir_name} {wildcards.sample}.meta.yaml >> $LOG 2>&1

        cp {params.rundir_name}/ani-tax-report.txt $OUTNAME >> $LOG
        """

rule taxcheck_summary:
    """
    Create a summary table from PGAP taxcheck ANI reports.
    Extracts best match, status, confidence, and top ANI hits for all samples.
    """
    input:
        reports = expand("{outdir}/annotation/taxcheck/{sample}.ani-tax-report.txt",
                        sample=SAMPLES, outdir="{outdir}"),
    output:
        summary_table = "{outdir}/annotation/taxcheck_summary.tsv",
    benchmark:
        "{outdir}/benchmarks/05_pgap/taxcheck_summary.tsv"
    log:
        "{outdir}/logs/05_pgap/taxcheck_summary.log"
    script:
        "../scripts/taxcheck_summary.py"

