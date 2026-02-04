bams=(${sample}.sorted.bam ${sample}.mapped.sorted.bam)
outdirs=(${sample} ${sample}.mapped)
mkdir -p CNVpytor

for ((i = 0; i < 2; i++))
do
  bam=${bams[i]}
  keyword=${outdirs[i]}
  file=CNVpytor/${keyword}.cnvpytor.txt
  if [ ! -f "${file}" ]; then
    cnvpytor -root CNVpytor/${keyword}.pytor -rd ${bam} -chrom $(seq -f 'chr%g' 1 22)
    cnvpytor -root CNVpytor/${keyword}.pytor -his 1000 -chrom $(seq -f 'chr%g' 1 22) -fasta /data/sixone/lllab/RRBS/annotation/GRCh38.p13.genome.fa
    cnvpytor -root CNVpytor/${keyword}.pytor -partition 1000
    cnvpytor -root CNVpytor/${keyword}.pytor -call 1000 > CNVpytor/${keyword}.cnvpytor.txt
  fi  
done

echo ${sample} CNVpytor finished

