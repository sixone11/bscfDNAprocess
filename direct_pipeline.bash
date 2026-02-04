#############################################
# 02 set the threads of each tools 
fastqc_threads=8
bismark_threads=3
bismark_extractor_threads=8
###############################################
# 03 run jobs at one time
fastqc_num=4
# bismark_num must less than 2
bismark_num=1
bismark_extractor_num=2
########################################################
########################################################################
# fastqc trim
if [[ ! -d fastqc ]]; then
    mkdir fastqc
fi
# 01 fastqc before trim
${fastqc} -o fastqc --noextract -t ${fastqc_threads} \
            ${sample}_R1.fastq.gz ${sample}_R2.fastq.gz  &
#######################################################################
# 02 fastqc after trim 
${trim_galore} \
   --path_to_cutadapt /data/sixone/software/anaconda3/envs/RRBS/bin/cutadapt \
   --cores 4 \
   --fastqc --fastqc_args "-o fastqc --noextract -t 8" \
   --paired \
   --stringency 3 \
   ${sample}_R1.fastq.gz \
   ${sample}_R2.fastq.gz  

mv ${sample}_R1_val_1.fq.gz ${sample}_R1.fq.gz 
mv ${sample}_R2_val_2.fq.gz ${sample}_R2.fq.gz 
#######################################################################
# 03 bismark
if [[ ! -d bismark ]]; then
    mkdir bismark
fi

fastq1=${wkd}/${sample}_R1.fq.gz
fastq2=${wkd}/${sample}_R2.fq.gz 

${bismark} \
--genome_folder ${genome_folder} \
--path_to_bowtie2 ${path_to_bowtie2} \
-1 ${fastq1} -2 ${fastq2} \
--bowtie2 \
-N 0 -L 20 -D 15 -R 2 \
--score_min L,0,-0.2 \
--multicore ${bismark_threads} \
-o bismark
#######################################################################
# 04 bismark_methylation_extractor
cd bismark

${bismark_methylation_extractor} \
--genome_folder ${genome_folder} \
--multicore ${bismark_extractor_threads} \
--comprehensive \
--buffer_size 10G \
-p \
--no_overlap \
--no_header \
--gzip \
--bedGraph \
--counts \
${sample}_R1_bismark_bt2_pe.bam 
coverage2cytosine \
    --genome_folder ${genome_folder} \
    -o ${sample} \
    --gzip \
    --merge_CpG  \
    --discordance 20 \
    ${sample}_R1_bismark_bt2_pe.bismark.cov.gz 
bam2nuc --genome_folder ${genome_folder} \
${sample}_R1_bismark_bt2_pe.bam

