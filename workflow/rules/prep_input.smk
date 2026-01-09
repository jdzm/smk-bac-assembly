## rules to prepare input files for the workflow

rule prepare_fastq:
    """
    Convert BAM file to compressed FASTQ format.
    Converts unaligned BAM files to FASTQ and compresses them for storage.
    """
    input:
        bam = lambda wildcards: f"{config['bam_dir']}/m84151_251129_025910_s3.hifi_reads.{SAMPLE_TO_BARCODE[wildcards.sample]}.bam",
    output:
        fastq_gz = "{outdir}/fastq/{sample}/{sample}.fastq.gz",
    params:
        threads = 4,
    threads:
        4
    resources:
        mem_mb = 8192,
    benchmark:
        "{outdir}/benchmarks/02_assembly/prepare_fastq_{sample}.tsv"
    log:
        "{outdir}/logs/02_assembly/prepare_fastq_{sample}.log"
    conda:
        "../envs/flye.yaml"
    shell:
        """
        samtools fastq -@ {params.threads} {input.bam} 2>{log} | \
            gzip -c > {output.fastq_gz} 2>>{log}
        """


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
        