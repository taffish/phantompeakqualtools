# phantompeakqualtools

`phantompeakqualtools` packages the upstream `run_spp.R` command for TAFFISH.

Package identity:

- name: `phantompeakqualtools`
- command: `taf-phantompeakqualtools`
- kind: `tool`
- version: `1.2.2-r1`
- TAFFISH app license: Apache-2.0
- upstream: <https://github.com/kundajelab/phantompeakqualtools>

## What This App Packages

The default command is the unwrapped upstream `run_spp.R` interface. It reads
mapped single-end tagAlign or BAM data and can calculate strand
cross-correlation, estimate fragment length, report NSC/RSC/Qtag QC metrics,
save a PDF/RData record, and call SPP narrow or regional peaks with a control.

The image also contains the upstream-required R packages, `samtools`, GNU
`awk`, `gzip`/`gunzip`, and `wget`. The bundled modified `spp 1.14` source gets
one compiler-only namespace qualification so it builds with GCC 12; the R and
statistical code are unchanged. The original archive, patched source archive,
patch recipe, licenses, and dependency records remain in the image.

## Scope

This app supports:

- cross-correlation QC and predominant fragment-length estimation
- tagAlign, tagAlign.gz, BAM, and BAM.gz inputs documented upstream
- PDF, RData, and 11-column metrics output
- SPP peak calling with FDR or requested peak count
- SOCK parallel cross-correlation through `-p=<nodes>`

This app does not provide paired-end preprocessing, read mapping, duplicate or
multimapper filtering, a reference database, a GPU path, or scientific
threshold selection for a particular assay.

## Container Contents

- `run_spp.R`: default upstream command
- `Rscript`: R 4.2.2 runtime
- `spp 1.14`, `caTools 1.18.2`, `snow 0.4.4`, `snowfall 1.84.6.2`,
  `bitops 1.0.7`, `Rsamtools 2.14.0`: direct R package stack
- `samtools 1.16.1`: BAM-to-tagAlign conversion used internally by upstream
- GNU `awk 5.2.1`: required because the BAM converter calls GNU `and()`
- `gzip`/`gunzip 1.12`, `wget 1.21.3`: compressed and optional HTTP helpers
- `zip 3.0` and `rm`: compression path used by bundled `spp::writewig`
- `bash` and POSIX `sh`: documented Unix shell environment and system-call layer

The image also retains architecture-specific Debian and R package inventories
under `/opt/phantompeakqualtools/share/provenance/`; the list above identifies
the direct public/runtime closure rather than every transitive system library.

## Usage

TAFFISH wrapper help is available independently of upstream:

```sh
taf-phantompeakqualtools --help
taf-phantompeakqualtools --version
```

The upstream script implements neither `--help` nor `--version`. Running it
without analysis arguments prints its usage and exits nonzero:

```sh
taf-phantompeakqualtools run_spp.R
```

Estimate cross-correlation and write all QC artifacts:

```sh
taf-phantompeakqualtools -- \
  -c=chip.tagAlign.gz \
  -savp=crosscorr.pdf \
  -savd=crosscorr.RData \
  -out=metrics.tsv \
  -rf
```

Call ten peaks against a control:

```sh
mkdir -p results
taf-phantompeakqualtools -- \
  -c=chip.tagAlign.gz \
  -i=control.tagAlign.gz \
  -npeak=10 \
  -savn=results/peaks.narrowPeak \
  -savr=results/regions.regionPeak \
  -rf
```

Because upstream options begin with `-`, place TAFFISH `--` before them when
using the default command. Automatic command mode is also available:

```sh
taf-phantompeakqualtools run_spp.R -c=chip.tagAlign -out=metrics.tsv
taf-phantompeakqualtools samtools --version
taf-phantompeakqualtools Rscript --version
```

## Inputs

| Input | Meaning | Notes |
| --- | --- | --- |
| `-c=<file>` | ChIP/signal alignments | Mandatory mapped single-end tagAlign or BAM; gzip accepted |
| `-i=<file>` | control alignments | Required when `-savn` or `-savr` requests peaks |
| `-s=min:step:max` | evaluated strand shifts | Default upstream range is `-500:5:1500` |
| `-x=min:max` | excluded peak-search range | Commonly excludes the read-length phantom region |
| `-p=<nodes>` | SOCK workers | Increases CPU and memory use |

Filter unmapped, low-quality, multimapping, and duplicate reads before this
step. Upstream warns that multimappers and PCR bottlenecking can strongly bias
the QC coefficients. Use simple paths without spaces or shell metacharacters:
several upstream `system()` calls concatenate paths without shell quoting.

## Output Notes

`-out=<file>` appends one 11-column row per run: input, effective depth,
fragment-length peak(s), correlations, phantom peak, minimum correlation, NSC,
RSC, and Qtag. PDF and RData outputs capture the correlation profile. Peak
outputs are gzip-compressed BED6+4 narrowPeak/regionPeak files.

Explicit names supplied to `-savn=`, `-savr=`, `-savp=`, or `-savd=` are used
as written; `-odir=` does not prefix an explicit name. Include the directory in
the explicit value. `-out=` appends, while `-rf` permits replacement of existing
plot, RData, and peak outputs.

## Resources, Databases, and Platform

The image has native `linux/amd64` and `linux/arm64` builds. It needs no
database, model download, GPU, service, or host bioinformatics executable.
Runtime memory scales with read count; `-p` starts local SOCK workers and may
multiply memory use.

The upstream URL detector recognizes only plain `http://`. Remote input invokes
`wget`, requires container networking and `-odir`, and is intentionally absent
from offline smoke tests. Prefer local mounted input; `https://` is not accepted
as a remote URL by upstream 1.2.2.

## Boundaries

- `-clean` can remove the original ChIP and control files visible through the
  mounted workspace. Use it only for disposable temporary inputs.
- Peak/QC values from tiny smoke fixtures prove execution, not scientific
  validity. Inspect real cross-correlation plots and select assay-appropriate
  ranges and thresholds.
- The upstream CLI accepts at most 17 arguments and has no conventional help or
  version flags.
- A known upstream save combination can reference `region.peaks` when RData is
  requested during narrow-only peak calling; request both peak forms or save
  cross-correlation RData separately.

## Testing

Seven independent offline smoke cases verify the R/runtime identity, tagAlign QC,
PDF and RData rendering, gzip plus parallel execution, BAM conversion,
narrowPeak/regionPeak calling, the bundled SPP WIG/ZIP helper, and retained
provenance/licenses. Build-time self-checks stay lightweight for QEMU-based
arm64 builds; real R analysis and PDF/peak generation run in container smoke
instead.

The multi-stage image excludes compiler tools. Its final install layer also
removes headers, static archives, unlinked sanitizer runtimes, and R dependency
example/test datasets; the complete smoke matrix is rerun after that pruning.

These checks do not replace validation with production read depth, expected
fragment size, suitable controls, or assay-specific quality thresholds.

## License and Citation

TAFFISH app packaging is Apache-2.0. Upstream phantompeakqualtools is
BSD-3-Clause. Its bundled modified `spp 1.14` declares GPL-2; the image retains
the corresponding source and license separately.

For formal use, cite Landt SG et al., *Genome Research* 22(9), 2012,
doi: [10.1101/gr.136184.111](https://doi.org/10.1101/gr.136184.111), and follow
the upstream README for the Kharchenko et al. SPP citation.
