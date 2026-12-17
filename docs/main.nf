nextflow.enable.dsl=2

params.r1 = null
params.r2 = null
params.outdir = 'verified'
params.threads = 8

process ARCHIVE {
    tag 'paired-fastq'
    cpus params.threads as int
    publishDir params.outdir, mode: 'copy', overwrite: false
    input:
    path r1, stageAs: 'R1.fastq.gz'
    path r2, stageAs: 'R2.fastq.gz'
    output:
    path 'pair.bp'
    path 'pack.json'
    path 'verified.sha256'
    script:
    """
    biopack pack -t ${task.cpus} --report pack.json -o pair.bp R1.fastq.gz R2.fastq.gz
    biopack verify -t ${task.cpus} --against R1.fastq.gz --against R2.fastq.gz pair.bp
    sha256sum pair.bp > verified.sha256
    """
}

workflow {
    if (!params.r1 || !params.r2) error 'Provide --r1 and --r2 as paired FASTQ.gz files'
    def left = file(params.r1, checkIfExists: true)
    def right = file(params.r2, checkIfExists: true)
    if (left.toRealPath() == right.toRealPath()) error 'Supply two distinct mates'
    if (file(params.outdir).exists()) error 'Use a new output directory'
    ARCHIVE(left, right)
}
