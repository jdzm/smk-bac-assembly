# Rules for assembly completeness assessment using BUSCO
from pathlib import Path

rule busco:
    """
    Run BUSCO (Benchmarking Universal Single-Copy Orthologs) to assess genome completeness.
    Uses the aeromonas_odb12 lineage database with genome mode.
    Runs in Docker container for consistency across platforms.
    """
    input:
        assembly = "{outdir}/assemblies/flye/{sample}/assembly.fasta",
    output:
        summary = "{outdir}/completeness/busco/{sample}/short_summary.specific.{lineage}.{sample}.txt",
    params:
        lineage = config["busco"]["lineage"],
        docker_image = config["busco"]["docker_image"],
        busco_workspace = "{outdir}/qc/completeness/busco/"
    threads:
        config["busco"]["threads"]
    benchmark:
        "{outdir}/benchmarks/busco_{lineage}_{sample}.tsv"
    log:
        "{outdir}/logs/04_busco_{lineage}_{sample}.log"
    shell:
        """
        OUTDIR=$(realpath {wildcards.outdir})
        INPUT=$(realpath {input.assembly})
        OUTPREF=$OUTDIR/completeness/busco/{wildcards.sample}
        LOG=$(realpath {log})
        WORKDIR=$(realpath {params.busco_workspace})

        docker run --rm \
          -u $(id -u) \
          -v $OUTDIR:$OUTDIR \
          -v $WORKDIR:/busco_wd \
          {params.docker_image} \
          busco \
            -c {threads} \
            -i $INPUT \
            -l {params.lineage} \
            -m genome -f --tar \
            --out $OUTPREF \
          > /dev/null 2> $LOG
        """
