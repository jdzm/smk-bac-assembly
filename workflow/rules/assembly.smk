# Rules for genome assembly using Flye

rule prepare_fastq:
    """
    Convert BAM file to compressed FASTQ format.
    Converts unaligned BAM files to FASTQ and compresses them for storage.
    """
    input:
        bam = lambda wildcards: f"{config['bam_dir']}/m84151_251129_025910_s3.hifi_reads.{SAMPLE_TO_BARCODE[wildcards.sample]}.bam",
    output:
        fastq_gz = temp("{outdir}/assemblies/flye/{sample}/{sample}.fastq.gz"),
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

rule flye_assembly:
    """
    Assemble long reads using Flye.
    Flye is a de novo assembler specifically designed for long reads (PacBio, Oxford Nanopore).
    """
    input:
        fastq_gz = "{outdir}/assemblies/flye/{sample}/{sample}.fastq.gz",
    output:
        assembly = "{outdir}/assemblies/flye/{sample}/assembly.fasta",
        graph = "{outdir}/assemblies/flye/{sample}/assembly_graph.gfa",
        info = "{outdir}/assemblies/flye/{sample}/assembly_info.txt",
    params:
        outdir = "{outdir}/assemblies/flye/{sample}",
        genome_size = config["flye"]["genome_size"],
        threads = config["flye"]["threads"],
    threads:
        config["flye"]["threads"]
    resources:
        mem_mb = lambda wildcards, attempt: config["flye"]["memory_gb"] * 1024 * attempt,
    benchmark:
        "{outdir}/benchmarks/02_assembly/flye_assembly_{sample}.tsv"
    log:
        "{outdir}/logs/02_assembly/flye_assembly_{sample}.log"
    conda:
        "../envs/flye.yaml"
    shell:
        """
        flye \
            --pacbio-hifi {input.fastq_gz} \
            --out-dir {params.outdir} \
            --genome-size {params.genome_size} \
            --threads {params.threads} \
            > {log} 2>&1
        """
