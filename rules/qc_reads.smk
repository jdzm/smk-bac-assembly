# Rules for QC on raw long reads using NanoPlot

rule nanoplot_reads_qc:
    """
    Run NanoPlot on BAM files to generate QC reports for raw reads.
    NanoPlot creates comprehensive visualizations and statistics for long reads.
    """
    input:
        ubam = lambda wildcards: f"{config['bam_dir']}/m84151_251129_025910_s3.hifi_reads.{SAMPLE_TO_BARCODE[wildcards.sample]}.bam",
    output:
        report = "{outdir}/qc/reads/{sample}_reads_qc_report.html",
        stats = "{outdir}/qc/reads/{sample}_reads_stats.txt",
        plot = "{outdir}/qc/reads/{sample}_len_vs_qual_scatter.png"
    params:
        outdir = "{outdir}/qc/reads/{sample}_nanoplot",
        threads = config["nanoplot"]["threads"],
    threads:
        config["nanoplot"]["threads"]
    resources:
        mem_mb = lambda wildcards, attempt: config["nanoplot"]["memory_gb"] * 1024 * attempt,
    log:
        "{outdir}/logs/01_nanoplot_{sample}.log"
    conda:
        "../envs/nanoplot.yaml"
    shell:
        """
        mkdir -p {params.outdir}
        
        NanoPlot \
            --ubam {input.ubam} \
            --threads {params.threads} \
            --outdir {params.outdir} \
            -c darkcyan \
            --prefix {wildcards.sample} \
            --tsv_stats \
            > {log} 2>&1
        
        # Copy main report to output directory
        cp {params.outdir}/{wildcards.sample}_NanoPlot-report.html {output.report}
        cp {params.outdir}/{wildcards.sample}_sequencing_summary.txt {output.stats}
        cp {params.outdir}/{wildcards.sample}_LengthvsQualityScatterPlot_dot.png {output.plot}

        """
