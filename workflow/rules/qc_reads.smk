# Rules for QC on raw long reads using NanoPlot

rule index_bam:
    """
    Index BAM file for NanoPlot.
    Creates a .bai index file required by NanoPlot.
    """
    input:
        bam = lambda wildcards: f"{config['bam_dir']}/m84151_251129_025910_s3.hifi_reads.{SAMPLE_TO_BARCODE[wildcards.sample]}.bam",
    output:
        bai = "{outdir}/bam_indices/{sample}.bam.bai",
    threads: 1
    resources:
        mem_mb = 2048,
    benchmark:
        "{outdir}/benchmarks/01_qc_reads/index_bam_{sample}.tsv"
    log:
        "{outdir}/logs/01_qc_reads/index_bam_{sample}.log"
    conda:
        "../envs/qc.yaml"
    shell:
        """
        samtools index {input.bam} {output.bai} > {log} 2>&1
        """

rule nanoplot_reads_qc:
    """
    Run NanoPlot on BAM files to generate QC reports for raw reads.
    NanoPlot creates comprehensive visualizations and statistics for long reads.
    """
    input:
        ubam = lambda wildcards: f"{config['bam_dir']}/m84151_251129_025910_s3.hifi_reads.{SAMPLE_TO_BARCODE[wildcards.sample]}.bam",
        bai = "{outdir}/bam_indices/{sample}.bam.bai",
    output:
        report = "{outdir}/qc/sequencing/nanoplot/report/{sample}_nanoplot_QC_report.html",
        stats = "{outdir}/qc/sequencing/nanoplot/stats/{sample}_nanoplot_QC_stats.txt",
        plot = "{outdir}/qc/sequencing/nanoplot/scatter/{sample}_nanoplot_QC_len_vs_qual_scatter.png"
    params:
        outdir = "{outdir}/qc/sequencing/nanoplot/{sample}",
        threads = config["nanoplot"]["threads"],
    threads:
        config["nanoplot"]["threads"]
    resources:
        mem_mb = lambda wildcards, attempt: config["nanoplot"]["memory_gb"] * 1024 * attempt,
    benchmark:
        "{outdir}/benchmarks/01_qc_reads/nanoplot_reads_qc_{sample}.tsv"
    log:
        "{outdir}/logs/01_qc_reads/nanoplot_reads_qc_{sample}.log"
    conda:
        "../envs/qc.yaml"
    shell:
        """
        NanoPlot \
            --ubam {input.ubam} \
            --threads {params.threads} \
            --outdir {params.outdir} \
            --prefix {wildcards.sample}_ \
            -c darkcyan --tsv_stats --dpi 300 \
            > {log} 2>&1
        
        # Copy main report to output directory
        cp {params.outdir}/{wildcards.sample}_NanoPlot-report.html {output.report}
        cp {params.outdir}/{wildcards.sample}_NanoStats.txt {output.stats}
        cp {params.outdir}/{wildcards.sample}_LengthvsQualityScatterPlot_dot.png {output.plot}

        rm -rf {params.outdir}
        """

rule longreadsum_qc:
    """
    Run longreadsum on BAM files for detailed long-read QC analysis.
    Provides comprehensive statistics on read characteristics and quality.
    """
    input:
        ubam = lambda wildcards: f"{config['bam_dir']}/m84151_251129_025910_s3.hifi_reads.{SAMPLE_TO_BARCODE[wildcards.sample]}.bam",
        bai = "{outdir}/bam_indices/{sample}.bam.bai",
    output:
        summary = "{outdir}/qc/sequencing/longreadsum/{sample}_longReadSum_QC.txt",
        html = "{outdir}/qc/sequencing/longreadsum/{sample}_longReadSum_QC.html",
    params:
        outdir = "{outdir}/qc/sequencing/longreadsum/{sample}",
    threads:
        4
    resources:
        mem_mb = 4096,
    benchmark:
        "{outdir}/benchmarks/01_qc_reads/longreadsum_qc_{sample}.tsv"
    log:
        "{outdir}/logs/01_qc_reads/longreadsum_qc_{sample}.log"
    conda:
        "../envs/qc.yaml"
    shell:
        """  
        longreadsum bam \
            -i {input.ubam} \
            -o {params.outdir} \
            --log {log} > {log} 2>&1
        
        mv {params.outdir}/bam_summary.txt {output.summary} 2>> {log}
        mv {params.outdir}/QC_bam.html {output.html} 2>> {log}
        """

rule nanoplot_qc_summary:
    """
    Create a summary table of NanoPlot QC statistics for all samples.
    Combines stats from individual sample reports into a single table with columns: sample, metric, value.
    """
    input:
        stats = expand("{outdir}/qc/sequencing/nanoplot/stats/{sample}_nanoplot_QC_stats.txt", 
                       sample=SAMPLES, outdir=config["outdir"])
    output:
        summary = "{outdir}/qc/sequencing/nanoplot/nanoplot_qc_summary.tsv"
    benchmark:
        "{outdir}/benchmarks/01_qc_reads/nanoplot_qc_summary.tsv"
    log:
        "{outdir}/logs/01_qc_reads/nanoplot_qc_summary.log"
    shell:
        """
        echo -e "sample\tmetric\tvalue" > {output.summary}
        
        for file in {input.stats}; do
            sample=$(basename "$file" _nanoplot_QC_stats.txt)
            awk -F'\t' 'NR>1 {{
                metric = $1
                value = $2
                if (metric ~ /^longest_read/) next
                if (metric ~ /^highest_Q_read/) next
                if (metric ~ /^Reads >Q/ && metric != "Reads >Q30:") next
                if (metric == "Reads >Q30:") {{
                    if (match(value, /\\([0-9]+\\.[0-9]+%\\)/)) {{
                        value = substr(value, RSTART+1, RLENGTH-2)
                    }}
                    metric = "reads_higher_Q30"
                }}
                print "'$sample'\t" metric "\t" value
            }}' "$file" >> {output.summary}
        done
        """
