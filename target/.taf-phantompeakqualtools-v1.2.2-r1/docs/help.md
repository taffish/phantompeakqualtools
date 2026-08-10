phantompeakqualtools 1.2.2-r1

Purpose:
  Run phantompeakqualtools cross-correlation QC, fragment-length estimation,
  PDF/RData export, and SPP peak calling on mapped single-end reads.

TAFFISH wrapper:
  taf-phantompeakqualtools --help
  taf-phantompeakqualtools --version
  taf-phantompeakqualtools -- -c=chip.tagAlign -out=metrics.tsv

Common workflows:
  taf-phantompeakqualtools -- -c=chip.tagAlign.gz -savp=plot.pdf -out=qc.tsv -rf
  taf-phantompeakqualtools -- -c=chip.tagAlign -i=control.tagAlign -npeak=1000 -savn=peaks.narrowPeak -rf
  taf-phantompeakqualtools -- -c=chip.bam -p=4 -out=qc.tsv

Packaged commands:
  run_spp.R    Default upstream command.
  Rscript      R runtime and package inspection.
  samtools     BAM conversion helper used internally by run_spp.R.
  gawk         GNU awk; its and() function is required for BAM input.
  gzip         Compressed-input and peak-output helper.
  wget         Optional plain-HTTP input helper.
  zip          Compression helper used by bundled spp::writewig.

Upstream usage and identity:
  run_spp.R has no --help or --version option.
  taf-phantompeakqualtools run_spp.R
                Prints upstream usage and exits nonzero by design.
  taf-phantompeakqualtools Rscript -e 'packageVersion("spp")'
                Reports the bundled spp version, 1.14.

Required input:
  -c=FILE       Mapped single-end tagAlign, tagAlign.gz, BAM, or BAM.gz.
  -i=FILE       Control file required for narrow/region peak calling.

Key options:
  -s=A:B:C      Minimum, step, and maximum strand shift.
  -x=A:B        Strand-shift interval excluded from peak selection.
  -speak=N      Use a specified cross-correlation peak shift.
  -p=N          Use N local SOCK workers.
  -fdr=F        FDR threshold for peak calling.
  -npeak=N      Request the top N peaks.
  -filtchr=PAT  Remove chromosomes matching PAT.
  -tmpdir=DIR   Temporary directory.
  -odir=DIR     Directory for automatically named outputs.

Key outputs:
  -out=FILE     Append an 11-column QC row with fragment length, NSC/RSC/Qtag.
  -savp=FILE    Write the cross-correlation PDF.
  -savd=FILE    Write cross-correlation or peak RData.
  -savn=FILE    Write a gzip-compressed narrowPeak file.
  -savr=FILE    Write a gzip-compressed regionPeak file.
  -rf           Permit replacement of existing plot/RData/peak output.

Output behavior:
  -out appends; it is not cleared by -rf.
  Explicit -sav*=FILE paths are used as written and are not prefixed by -odir.
  Peak output is FILE.gz after upstream runs gzip -f.

Platform and resources:
  Native linux/amd64 and linux/arm64; no database, model, GPU, or service.
  Memory scales with read count. Parallel -p workers can multiply memory use.

Boundaries:
  Put TAFFISH -- before default-command options because they begin with '-'.
  Filter multimappers, low-quality reads, and duplicates before this analysis.
  Use paths without spaces or shell metacharacters; upstream shell calls do not
  quote every path.
  -clean may delete original mounted inputs. Use it only for temporary files.
  Only plain http:// is recognized as remote input; networking and -odir are
  required. Prefer local files; https:// is not recognized as a URL upstream.
  Tiny smoke fixtures validate execution, not scientific thresholds or quality.

Wrapper options:
  taf-phantompeakqualtools --help       Show this TAFFISH help.
  taf-phantompeakqualtools --version    Show TAFFISH wrapper version.
  taf-phantompeakqualtools --compile    Print generated wrapper shell code.
  taf-phantompeakqualtools -- ARGS      Pass option-leading ARGS to run_spp.R.

Detailed documentation:
  https://github.com/taffish/phantompeakqualtools
  https://github.com/kundajelab/phantompeakqualtools/tree/1.2.2
