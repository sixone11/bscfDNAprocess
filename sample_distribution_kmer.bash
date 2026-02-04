#!/bin/bash
bedtools bamtobed -i ${sample}_R1_bismark_bt2_pe.bam -bedpe > ${sample}.bam.bed
awk '{OFS="\t"} {if($3<=$6){print $1,$2,$6}else{print $1,$2,$3}}' ${sample}.bam.bed > ${sample}.select.bam.bed
cat ${sample}.select.bam.bed|grep ^chr[0-9]|awk '{OFS="\t"} {if($4=="+"){print $1,$2,$2+4,$4,$4,$4}else{print $1,$3-4,$3,$4,$4,$4}}'> ${sample}.select.sorted.bam.bed
################################################
bedtools getfasta -fi /data/sixone/lllab/RRBS/annotation/GRCh38.p13.genome.fa \
-tab -s \
-bed  ${sample}.select.sorted.bam.bed \
-fo ${sample}.select.sorted.bam.bed.fa.txt
####################################################################
Rscript -e '
args <- commandArgs(trailingOnly = TRUE)     
sample <- args[1]
packages <- c("glue","dplyr","data.table")
packageswarning <- sapply(packages,function(x){suppressMessages(library(x,character.only=TRUE))})
data <- fread(glue("{sample}.select.sorted.bam.bed.fa.txt"),header=FALSE,sep="\t")
colnames(data) <- c("name","endmotif")
data.count <- data %>% group_by(endmotif) %>% summarize(count=n())
index <- which(grepl("N",data.count$endmotif))
data.count <- data.count[-index,]
data.count <- data.count %>% data.frame %>% arrange(endmotif) %>% mutate(ratio=count/sum(count))
outfile <- glue("{sample}.4mer.matrix.txt")
fwrite(data.count,file=outfile,col.names=F,sep="\t",append=FALSE,quote=F,row.names=F)
' ${sample}

'rm' ${sample}.select.sorted.bam.bed.fa.txt

