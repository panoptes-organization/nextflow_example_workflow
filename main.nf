#!/usr/bin/env nextflow

/*
 * Nextflow example workflow to test panoptes
 * (https://github.com/panoptes-organization/panoptes).
 *
 * The same small reference pipeline as the Snakemake example workflow:
 * sort and index each sample's BAM, count reads per gene with HTSeq, and
 * merge the per-sample counts into one matrix.
 */

process SAMTOOLS_SORT {
    tag "${sample}"
    conda "${moduleDir}/envs/samtools.yaml"

    input:
    tuple val(sample), path(bam)

    output:
    tuple val(sample), path("${sample}.sorted.bam")

    script:
    """
    samtools sort ${bam} > ${sample}.sorted.bam
    """

    stub:
    """
    touch ${sample}.sorted.bam
    """
}

process SAMTOOLS_INDEX {
    tag "${sample}"
    conda "${moduleDir}/envs/samtools.yaml"

    input:
    tuple val(sample), path(bam)

    output:
    tuple val(sample), path(bam), path("${bam}.bai")

    script:
    """
    samtools index ${bam}
    """

    stub:
    """
    touch ${bam}.bai
    """
}

process HTSEQ_COUNT {
    tag "${sample}"
    conda "${moduleDir}/envs/htseq.yaml"
    publishDir params.outdir, mode: 'copy'
    // Fail the first attempt of one sample when --simulate_retry is set,
    // to exercise panoptes' handling of a retried task.
    errorStrategy { task.attempt < 2 ? 'retry' : 'terminate' }
    maxRetries 1

    input:
    tuple val(sample), path(bam), path(bai)
    path gtf

    output:
    path "${sample}.htseq.tsv"

    script:
    def failNow = (params.simulate_failure && sample == params.failing_sample) ||
                  (params.simulate_retry && sample == params.failing_sample && task.attempt == 1)
    """
    ${failNow ? "echo 'Simulated failure for ${sample} (attempt ${task.attempt})' >&2; exit 1" : ''}
    htseq-count \\
        --format bam \\
        --order pos \\
        --stranded yes \\
        --type exon \\
        --idattr gene_id \\
        --mode union \\
        ${bam} ${gtf} > ${sample}.htseq.tsv
    """

    stub:
    """
    touch ${sample}.htseq.tsv
    """
}

process MERGE_RESULTS {
    conda "${moduleDir}/envs/coreutils.yaml"
    publishDir params.outdir, mode: 'copy'

    input:
    path counts

    output:
    path "counts.htseq.merged.tsv"

    script:
    """
    paste ${counts} | grep -v "^_" > counts.htseq.merged.tsv
    """

    stub:
    """
    touch counts.htseq.merged.tsv
    """
}

workflow {
    samples = channel
        .fromList(params.samples)
        .map { sample -> tuple(sample, file("${params.input_dir}/${sample}.bam", checkIfExists: true)) }
    gtf = file(params.gtf, checkIfExists: true)

    sorted = SAMTOOLS_SORT(samples)
    indexed = SAMTOOLS_INDEX(sorted)
    counts = HTSEQ_COUNT(indexed, gtf)
    // Keep the samples' order from params.samples, so the merged matrix has
    // the same column order as the Snakemake example workflow.
    MERGE_RESULTS(counts.toSortedList { a, b ->
        params.samples.indexOf(a.name - '.htseq.tsv') <=> params.samples.indexOf(b.name - '.htseq.tsv')
    })
}
