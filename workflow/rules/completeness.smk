# Rules for assembly completeness assessment using BUSCO
from pathlib import Path

rule busco_download:
    """
    Download BUSCO lineage dataset.
    Downloads the reference sequences for a given BUSCO lineage.
    The lineage can be specified as a wildcard to support multiple lineages.
    """
    output:
        refseq_db = "{outdir}/completeness/busco/busco_downloads/lineages/{lineage}/refseq_db.faa.gz",
    params:
        download_dir = "completeness/busco/busco_downloads",
        docker_image = config["busco"]["docker_image"],
        outdir = lambda wc: str(Path(wc.outdir).resolve()),
        lineage = "{lineage}",
    threads:
        4
    benchmark:
        "{outdir}/benchmarks/04_completeness/busco_download_{lineage}.tsv"
    log:
        "{outdir}/logs/04_completeness/busco_download_{lineage}.log"
    shell:
        """
        OUTDIR=$(realpath {wildcards.outdir})
        DOWNLOAD_DIR="$OUTDIR/{params.download_dir}"
        WORKDIR=$OUTDIR/completeness/busco/

        docker run --rm \
          -u $(id -u) \
          -v $OUTDIR:$OUTDIR \
          -v $WORKDIR:/busco_wd \
          {params.docker_image} \
          busco -c {threads} \
            --download {params.lineage} \
            --download_path "$DOWNLOAD_DIR" \
          > /dev/null 2> {log}
        """

rule busco:
    """
    Run BUSCO (Benchmarking Universal Single-Copy Orthologs) to assess genome completeness.
    Uses the aeromonas_odb12 lineage database with genome mode.
    Runs in Docker container for consistency across platforms.
    """
    input:
        assembly = "{outdir}/assemblies/flye/{sample}/assembly.fasta",
        refseq_db = "{outdir}/completeness/busco/busco_downloads/lineages/{lineage}/refseq_db.faa.gz",
    output:
        summary = "{outdir}/completeness/busco/{sample}/short_summary.specific.{lineage}.{sample}.txt",
    params:
        lineage = config["busco"]["lineage"],
        docker_image = config["busco"]["docker_image"],
        busco_workspace = "{outdir}/completeness/busco/",
        busco_downloads = "{outdir}/completeness/busco/busco_downloads",
    threads:
        config["busco"]["threads"]
    benchmark:
        "{outdir}/benchmarks/04_completeness/busco_{lineage}_{sample}.tsv"
    log:
        "{outdir}/logs/04_completeness/busco_{lineage}_{sample}.log"
    shell:
        """
        ROOT_OUT=$(realpath {wildcards.outdir})
        INPUT=$(realpath {input.assembly})
        LOG=$(realpath {log})
        WORKDIR=$(realpath {params.busco_workspace})
        BUSCO_DOWNLOADS=$(realpath {params.busco_downloads})

        docker run --rm \
          -u $(id -u) \
          -v $ROOT_OUT:$ROOT_OUT \
          -v $BUSCO_DOWNLOADS:$BUSCO_DOWNLOADS \
          -v $WORKDIR:/busco_wd \
          {params.docker_image} \
          busco \
            -c {threads} \
            -i $INPUT -l {params.lineage} \
            --offline --download_path $BUSCO_DOWNLOADS \
            -m genome -f --tar \
            --out {wildcards.sample} \
          > /dev/null 2> $LOG
        """

rule busco_summary:
    """
    Create a summary table from BUSCO results across all samples.
    Parses the BUSCO short summary files and extracts key metrics into a tabular format.
    """
    input:
        summaries = expand("{outdir}/completeness/busco/{sample}/short_summary.specific.{lineage}.{sample}.txt",
                          sample=SAMPLES, outdir=config["outdir"], lineage=config["busco"]["lineage"]),
    output:
        summary_table = "{outdir}/completeness/busco/busco_summary_{lineage}.tsv",
    params:
        lineage = config["busco"]["lineage"],
    benchmark:
        "{outdir}/benchmarks/04_completeness/busco_summary_{lineage}.tsv"
    log:
        "{outdir}/logs/04_completeness/busco_summary_{lineage}.log"
    script:
        "../scripts/busco_summary.py"
        