#!/usr/bin/env nextflow

process SAMTOOLS_INDEX {

    // community.wave.seqera.io/library/gatk4:4.5.0.0--730ee8817e436867
    container 'community.wave.seqera.io/library/samtools:1.20--b5dfbd93de237464'


    input:
        path input_bam

    output:
        tuple path(input_bam), path("${input_bam}.bai")

    script:
    """
        samtools index '${input_bam}'
    """

}

process GATK4_HAPLOTYPE_CALLER {

    container 'community.wave.seqera.io/library/gatk4:4.5.0.0--730ee8817e436867'
    publishDir params.outdir, mode: 'symlink'

    input:
        tuple path(input_bam), path(input_bam_index)
        path ref_fasta
        path ref_index
        path ref_dict
        path interval_list
    output:
        path "${input_bam}.vcf", emit: vcf
        path "${input_bam}.vcf.idx", emit: idx
    script:
        """
        gatk HaplotypeCaller \
            -R ${ref_fasta} \
            -I ${input_bam} \
            -O ${input_bam}.vcf \
            -L ${interval_list}
        """
}

params.reads_bam = "${projectDir}/data/sample_bams.txt"
params.outdir        = "results_genomics"

params.reference       = "${projectDir}/data/ref/ref.fasta"
params.reference_index = "${projectDir}/data/ref/ref.fasta.fai"
params.reference_dict  = "${projectDir}/data/ref/ref.dict"
params.interval_list   = "${projectDir}/data/ref/intervals.bed"
workflow {

    // Create input channel

    reads_ch = channel.fromPath(params.reads_bam).view {x -> "Before: ${x}"}.splitText().view{x->"After: ${x}"}

    ref_file       = file(params.reference)
    ref_index_file = file(params.reference_index)
    ref_dict_file  = file(params.reference_dict)
    intervals_file = file(params.interval_list)

    SAMTOOLS_INDEX(reads_ch)
    SAMTOOLS_INDEX.out.view()
    GATK4_HAPLOTYPE_CALLER(
        SAMTOOLS_INDEX.out,
        ref_file,
        ref_index_file,
        ref_dict_file,
        intervals_file
        )
    // Create index file for input BAM file

}
