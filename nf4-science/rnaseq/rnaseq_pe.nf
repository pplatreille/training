#!/usr/bin/env nextflow

// Module INCLUDE statements
include { FASTQC } from './modules/fastqc_pe.nf'
include { TRIM_GALORE } from './modules/trim_galore_pe.nf'
include { HISAT2_ALIGN } from './modules/hisat2_align_pe.nf'
include { MULTIQC } from './modules/multiqc.nf'

/*
 * Pipeline parameters
 */

// process TRIM_GALORE {
//     container 'community.wave.seqera.io/library/trim-galore:0.6.10--1bf8ca4e1967cd18'

// }
// process HISAT2_ALIGN {
//     container 'community.wave.seqera.io/library/hisat2_samtools:5e49f68a37dc010e'
// }
// process MULTIQC {
//     container 'community.wave.seqera.io/library/pip_multiqc:a3c26f6199d64b7c'
// }
// Primary input
params.reads = "data/reads/ENCSR000COQ1_1.fastq.gz"
params.input_csv = "data/paired-end.csv"
params.hisat2_index_zip = "data/genome_index.tar.gz"
params.report_id = "all_paired-end"
workflow {
    // Create input channel
    read_ch = channel.fromPath(params.input_csv)
                        .splitCsv(header:true)
                        .map { row -> [file(row.fastq_1), file(row.fastq_2)] }


    // Call processes
    FASTQC(read_ch)
    TRIM_GALORE(read_ch)
    HISAT2_ALIGN(TRIM_GALORE.out.trimmed_reads, file(params.hisat2_index_zip))
    MULTIQC(
        FASTQC.out.zip.mix(
            FASTQC.out.html,
            TRIM_GALORE.out.trimming_reports,
            TRIM_GALORE.out.fastqc_reports_1,
            TRIM_GALORE.out.fastqc_reports_2,
            HISAT2_ALIGN.out.log
        ).collect(),
        params.report_id
    )
}
