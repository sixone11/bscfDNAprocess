threads=5
samtools sort \
      -T tmp \
      -@ ${threads} \
      ${sample}_R1_bismark_bt2_pe.bam \
      > ${sample}.sorted.bam &

samtools view \
  -b -F 4 \
  -@ ${threads} \
  ${sample}.sorted.bam \
  > ${sample}.mapped.sorted.bam &
wait
samtools index ${sample}.sorted.bam  & 
samtools index ${sample}.mapped.sorted.bam & 
wait
picard CollectInsertSizeMetrics \
	-M 0 \
        -I ${sample}.sorted.bam \
        -O ${sample}.insert_size_metrics.txt \
        -H ${sample}.insert_size_histogram.pdf &

picard CollectInsertSizeMetrics \
	-M 0 \
        -I ${sample}.mapped.sorted.bam \
        -O ${sample}.mapped.insert_size_metrics.txt \
        -H ${sample}.mapped.insert_size_histogram.pdf &
wait

mkdir -p  CollectInsertSizeMetrics
mv ${sample}.mapped.insert_size_metrics.txt ${sample}.insert_size_histogram.pdf \
${sample}.mapped.insert_size_metrics.txt ${sample}.mapped.insert_size_histogram.pdf  \
CollectInsertSizeMetrics
# calculate length
source bamPEFragmentSize.bash ${sample}
# run CNVpytor
source CNVpytor.bash ${sample}

