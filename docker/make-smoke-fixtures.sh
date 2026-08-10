#!/bin/sh
set -eu

mode=${1:?fixture mode required}
out=${2:?output directory required}
mkdir -p "$out"

make_chip() {
  gawk 'BEGIN {
    OFS="\t";
    for (i=0; i<600; i++) {
      p=1000+i*40+(i%7);
      print "chr1",p,p+36,"N",1000,"+";
      m=p+145+(i%5);
      print "chr1",m,m+36,"N",1000,"-";
    }
    for (i=0; i<300; i++) {
      p=2000+i*73+(i%11);
      print "chr2",p,p+36,"N",1000,"+";
      m=p+135+(i%9);
      print "chr2",m,m+36,"N",1000,"-";
    }
  }' > "$out/chip.tagAlign"
}

make_control() {
  gawk 'BEGIN {
    OFS="\t";
    for (i=0; i<900; i++) {
      p=500+i*53+(i%17);
      strand=(i%2==0 ? "+" : "-");
      print (i%3==0 ? "chr2" : "chr1"),p,p+36,"N",1000,strand;
    }
  }' > "$out/control.tagAlign"
}

case "$mode" in
  tagalign)
    make_chip
    ;;
  gzip)
    make_chip
    gzip -c "$out/chip.tagAlign" > "$out/chip.tagAlign.gz"
    rm "$out/chip.tagAlign"
    ;;
  bam)
    {
      printf '@HD\tVN:1.6\tSO:unsorted\n'
      printf '@SQ\tSN:chr1\tLN:1000000\n'
      gawk 'BEGIN {
        seq="AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA";
        qual="IIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIII";
        OFS="\t";
        for (i=0; i<800; i++) {
          p=1001+i*45+(i%5);
          print "read" i "p",0,"chr1",p,60,"36M","*",0,0,seq,qual;
          print "read" i "m",16,"chr1",p+145+(i%7),60,"36M","*",0,0,seq,qual;
        }
      }'
    } > "$out/chip.sam"
    samtools view -b -o "$out/chip.bam" "$out/chip.sam"
    rm "$out/chip.sam"
    gzip -c "$out/chip.bam" > "$out/chip.bam.gz"
    rm "$out/chip.bam"
    ;;
  peaks)
    make_chip
    make_control
    ;;
  *)
    printf 'unknown fixture mode: %s\n' "$mode" >&2
    exit 2
    ;;
esac
