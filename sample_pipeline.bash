#!/bin/bash
#!/usr/bin/env bash

VERSION="1.0.0"

usage() {
    echo "Usage: $0 -w|--workdir <workdir> -s|--sample <sample_name>"
    echo "  -w, --workdir   Working directory (fastq location), fastq files should be named as ${sample}_R1.fastq.gz and ${sample}_R2.fastq.gz"
    echo "  -s, --sample    Sample name"
    echo "  -v, --version   Show version information"
    exit 1
}

show_version() {
    echo "$(basename "$0") version ${VERSION}"
    exit 0
}

# Parse arguments (short + long options)
ARGS=$(getopt -o w:s:v -l workdir:,sample:,version -- "$@")
if [[ $? -ne 0 ]]; then
    usage
fi

eval set -- "$ARGS"

while true; do
    case "$1" in
        -w|--workdir)
            wkd="$2"
            shift 2
            ;;
        -s|--sample)
            sample="$2"
            shift 2
            ;;
        -v|--version)
            show_version
            ;;
        --)
            shift
            break
            ;;
        *)
            usage
            ;;
    esac
done


# Check required arguments
if [[ -z "${wkd}" || -z "${sample}" ]]; then
    echo "Error: Missing required arguments"
    usage
fi
#######################################################
# 0 Initialization the path of software
genome_folder=/data/sixone/lllab/RRBS/annotation
fastqc=/data/itmll/xwsun/software/FastQC/fastqc
trim_galore=/data/itmll/xwsun/software/TrimGalore-master/trim_galore
path_to_bowtie2=/data/itmll/xwsun/software/bowtie2-2.4.1-linux-x86_64
bismark=/data/itmll/xwsun/software/Bismark-0.22.3/bismark
bismark_methylation_extractor=/data/itmll/xwsun/software/Bismark-0.22.3/bismark_methylation_extractor
samtools=/data/sixone/software/anaconda2/bin/samtools
########################################
PATH=/data2/sixone/chaos/bscfDNAprocess:${PATH}
date;echo pipeline start
########################################
source direct_pipeline.bash
########################################
cd ${wkd}/bismark
source sample_picard_CollectInsertSizeMetrics.bash ${sample}
########################################
source sample_distribution_kmer.bash ${sample}
########################################
date;echo pipeline end
########################################

