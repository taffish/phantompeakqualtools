# phantompeakqualtools

phantompeakqualtools estimates fragment length and reports strand cross-correlation metrics from mapped single-end reads.

phantompeakqualtools is developed by the [phantompeakqualtools project](https://github.com/kundajelab/phantompeakqualtools). [TAFFISH](https://taffish.com) maintains this package and its container images.

> If you find TAFFISH useful in your research, please [cite our paper](https://doi.org/10.1093/bioinformatics/btag825).

**TAFFISH Tool** · `phantompeakqualtools` · `1.2.2-r1`

📖 **Documentation** — Find installation instructions and package help on [TAFFISH Hub](https://taffish.github.io/en/apps/phantompeakqualtools/1.2.2-r1/).\
📦 **Container images** — Available on [Docker Hub](https://hub.docker.com/r/taffish/phantompeakqualtools) and [GHCR](https://github.com/taffish/phantompeakqualtools/pkgs/container/phantompeakqualtools).

**[Installation](#installation) · [Data and Databases](#data-and-databases) · [Quick Start](#quick-start) · [Usage](#usage) · [Inputs and Outputs](#inputs-and-outputs) · [Technical Details](#technical-details) · [Citation](#license-and-citation)**

## What's Included

phantompeakqualtools 1.2.2 uses `run_spp.R` with R 4.2.2 and `spp` 1.14 for strand cross-correlation and peak reports from mapped single-end reads. The `-out` option appends rows, and `-clean` can delete the original mounted inputs.

The remote input handler recognizes plain HTTP and calls `wget`. It treats HTTPS addresses as local paths.

## Installation

New to TAFFISH? [Install TAFFISH](https://github.com/taffish/taffish-docs/blob/main/en/quick-start.en.md#install-taffish) and prepare a supported container backend first.

Container platforms: `linux/amd64`, `linux/arm64`.

```sh
taf update
taf install phantompeakqualtools 1.2.2-r1
```

## Data and Databases

### Resources, Databases, and Platform

The image has native `linux/amd64` and `linux/arm64` builds. It needs no
database, model download, GPU, service, or host bioinformatics executable.
Runtime memory scales with read count; `-p` starts local SOCK workers and may
multiply memory use.

The upstream URL detector recognizes only plain `http://`. Remote input invokes
`wget`, requires container networking and `-odir`, and is intentionally absent
from offline smoke tests. Prefer local mounted input; `https://` is not accepted
as a remote URL by upstream 1.2.2.

## Quick Start

Use filtered alignments in `chip.tagAlign.gz` and fresh paths for the metrics, plot and R data file.

```sh
taf-phantompeakqualtools-v1.2.2-r1 --  -c=chip.tagAlign.gz  -savp=crosscorr.pdf  -savd=crosscorr.RData  -out=metrics.tsv  -rf
```

Check the 11-column row in `metrics.tsv` and the profile in `crosscorr.pdf`; `crosscorr.RData` holds the R data.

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

### TAFFISH help

```sh
taf-phantompeakqualtools-v1.2.2-r1 --help
```

See [this release on TAFFISH Hub](https://taffish.github.io/en/apps/phantompeakqualtools/1.2.2-r1/) for the original help and, where available, structured guides, parameters and command previews.

## Inputs and Outputs

### Inputs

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

### Output Notes

`-out=<file>` appends one 11-column row per run: input, effective depth,
fragment-length peak(s), correlations, phantom peak, minimum correlation, NSC,
RSC, and Qtag. PDF and RData outputs capture the correlation profile. Peak
outputs are gzip-compressed BED6+4 narrowPeak/regionPeak files.

Explicit names supplied to `-savn=`, `-savr=`, `-savp=`, or `-savd=` are used
as written; `-odir=` does not prefix an explicit name. Include the directory in
the explicit value. `-out=` appends, while `-rf` permits replacement of existing
plot, RData, and peak outputs.

## Technical Details

Release: [v1.2.2-r1](https://github.com/taffish/phantompeakqualtools/tree/v1.2.2-r1) · [Package manifest](https://github.com/taffish/phantompeakqualtools/blob/887ff44f0e31cd94137df9dc5e18d88871b2a494/taffish.toml) · Image: `ghcr.io/taffish/phantompeakqualtools:1.2.2-r1`

<details>
<summary>Package overview</summary>

`phantompeakqualtools` packages the upstream `run_spp.R` command for TAFFISH.

Package identity:

- name: `phantompeakqualtools`
- command: `taf-phantompeakqualtools`
- kind: `tool`
- version: `1.2.2-r1`
- TAFFISH app license: Apache-2.0
- upstream: <https://github.com/kundajelab/phantompeakqualtools>

</details>

<details>
<summary>What This App Packages</summary>

The default command is the unwrapped upstream `run_spp.R` interface. It reads
mapped single-end tagAlign or BAM data and can calculate strand
cross-correlation, estimate fragment length, report NSC/RSC/Qtag QC metrics,
save a PDF/RData record, and call SPP narrow or regional peaks with a control.

The image also contains the upstream-required R packages, `samtools`, GNU
`awk`, `gzip`/`gunzip`, and `wget`. The bundled modified `spp 1.14` source gets
one compiler-only namespace qualification so it builds with GCC 12; the R and
statistical code are unchanged. The original archive, patched source archive,
patch recipe, licenses, and dependency records remain in the image.

</details>

<details>
<summary>Scope</summary>

This app supports:

- cross-correlation QC and predominant fragment-length estimation
- tagAlign, tagAlign.gz, BAM, and BAM.gz inputs documented upstream
- PDF, RData, and 11-column metrics output
- SPP peak calling with FDR or requested peak count
- SOCK parallel cross-correlation through `-p=<nodes>`

This app does not provide paired-end preprocessing, read mapping, duplicate or
multimapper filtering, a reference database, a GPU path, or scientific
threshold selection for a particular assay.

</details>

<details>
<summary>Container Contents</summary>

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

</details>

<details>
<summary>Boundaries</summary>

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

</details>

<details>
<summary>Testing</summary>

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

</details>

## License and Citation

TAFFISH packaging: `Apache-2.0`.

Upstream license information: BSD-3-Clause.

TAFFISH app packaging is Apache-2.0. Upstream phantompeakqualtools is
BSD-3-Clause. Its bundled modified `spp 1.14` declares GPL-2; the image retains
the corresponding source and license separately.

For formal use, cite Landt SG et al., *Genome Research* 22(9), 2012,
doi: [10.1101/gr.136184.111](https://doi.org/10.1101/gr.136184.111), and follow
the upstream README for the Kharchenko et al. SPP citation.

### Citing TAFFISH

Han K et al. [TAFFISH: shell-native command-level reproducibility for bioinformatics](https://doi.org/10.1093/bioinformatics/btag825). *Bioinformatics*. 2026;42(12):btag825.
