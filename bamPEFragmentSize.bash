#!/bin/bash
mkdir bamPEFragmentSize
bams=(${sample}.sorted.bam ${sample}.mapped.sorted.bam)
outdirs=(${sample} ${sample}.mapped)
for ((i = 0; i < 2; i++))
do
bam=${bams[i]}
outdir=${outdirs[i]}
bamPEFragmentSize \
-hist bamPEFragmentSize/${outdir}.png \
--plotTitle "Fragment size of PE data" \
--numberOfProcessors 15 \
-b ${bam} \
--samplesLabel ${outdir} \
&> bamPEFragmentSize/${outdir}_fragmentSize.txt &
done

wait
