FROM debian:12-slim AS builder

ARG PPQT_VERSION=1.2.2
ARG PPQT_COMMIT=8d2b2d18c686d894ef5908b37da7adf72a07ef42
ARG PPQT_SOURCE_SHA256=b31263b64aefe97bdc4d7fae138f515a7d7a60cd05031d38dd89a10f9ee10cd1

ENV DEBIAN_FRONTEND=noninteractive

RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends ca-certificates; \
    rm -rf /var/lib/apt/lists/*; \
    sed -i 's|http://deb.debian.org|https://deb.debian.org|g' \
      /etc/apt/sources.list.d/debian.sources; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
      curl \
      libboost-dev \
      r-base-dev \
      r-bioc-rsamtools \
      r-cran-bitops \
      r-cran-catools \
      r-cran-snow \
      r-cran-snowfall; \
    rm -rf /var/lib/apt/lists/*

COPY docker/spp-gcc12.sed /tmp/spp-gcc12.sed

RUN set -eux; \
    curl --retry 5 --retry-delay 2 --retry-all-errors -fsSL \
      "https://codeload.github.com/kundajelab/phantompeakqualtools/tar.gz/refs/tags/${PPQT_VERSION}" \
      -o "/tmp/phantompeakqualtools-${PPQT_VERSION}.tar.gz"; \
    echo "${PPQT_SOURCE_SHA256}  /tmp/phantompeakqualtools-${PPQT_VERSION}.tar.gz" \
      | sha256sum -c -; \
    mkdir -p /tmp/ppqt /tmp/spp-source; \
    tar -xzf "/tmp/phantompeakqualtools-${PPQT_VERSION}.tar.gz" \
      -C /tmp/ppqt --strip-components=1; \
    tar -xzf /tmp/ppqt/spp_1.14.tar.gz \
      -C /tmp/spp-source --strip-components=1; \
    sed -i -f /tmp/spp-gcc12.sed \
      /tmp/spp-source/src/bed2vector.cpp \
      /tmp/spp-source/src/maqread.cpp; \
    R CMD INSTALL --library=/usr/local/lib/R/site-library /tmp/spp-source; \
    strip --strip-unneeded /usr/local/lib/R/site-library/spp/libs/spp.so; \
    Rscript -e "stopifnot(as.character(packageVersion('spp')) == '1.14')"; \
    tar -czf /tmp/spp-1.14-taffish-gcc12.tar.gz -C /tmp/spp-source .; \
    printf '%s\n' \
      "upstream=kundajelab/phantompeakqualtools" \
      "tag=${PPQT_VERSION}" \
      "commit=${PPQT_COMMIT}" \
      "source_sha256=${PPQT_SOURCE_SHA256}" \
      "bundled_spp=1.14" \
      "patch=spp-gcc12.sed" \
      > /tmp/source.txt

FROM debian:12-slim

ARG PPQT_VERSION=1.2.2
ARG PPQT_SOURCE_SHA256=b31263b64aefe97bdc4d7fae138f515a7d7a60cd05031d38dd89a10f9ee10cd1

ENV DEBIAN_FRONTEND=noninteractive

RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends ca-certificates; \
    rm -rf /var/lib/apt/lists/*; \
    sed -i 's|http://deb.debian.org|https://deb.debian.org|g' \
      /etc/apt/sources.list.d/debian.sources; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
      gawk \
      gzip \
      r-base-core \
      r-bioc-rsamtools \
      r-cran-bitops \
      r-cran-catools \
      r-cran-snow \
      r-cran-snowfall \
      samtools \
      wget \
      zip; \
    rm -rf /var/lib/apt/lists/*; \
    rm -rf /usr/include /usr/lib/gcc; \
    find /usr/lib -type f -name '*.a' -delete; \
    rm -f \
      /usr/lib/*-linux-gnu/libasan.so.* \
      /usr/lib/*-linux-gnu/libhwasan.so.* \
      /usr/lib/*-linux-gnu/liblsan.so.* \
      /usr/lib/*-linux-gnu/libtsan.so.* \
      /usr/lib/*-linux-gnu/libubsan.so.*; \
    rm -rf \
      /usr/lib/R/site-library/Biostrings/extdata \
      /usr/lib/R/site-library/GenomeInfoDb/extdata \
      /usr/lib/R/site-library/GenomicRanges/extdata \
      /usr/lib/R/site-library/IRanges/extdata \
      /usr/lib/R/site-library/Rhtslib/testdata \
      /usr/lib/R/site-library/Rsamtools/extdata; \
    install -d \
      /opt/phantompeakqualtools/share/doc/phantompeakqualtools \
      /opt/phantompeakqualtools/share/licenses/phantompeakqualtools \
      /opt/phantompeakqualtools/share/licenses/spp \
      /opt/phantompeakqualtools/share/patches \
      /opt/phantompeakqualtools/share/provenance \
      /opt/phantompeakqualtools/share/source/phantompeakqualtools \
      /opt/phantompeakqualtools/share/testdata

COPY --from=builder /usr/local/lib/R/site-library/spp /usr/local/lib/R/site-library/spp
COPY --from=builder /tmp/ppqt/run_spp.R /usr/local/bin/run_spp.R
COPY --from=builder /tmp/ppqt/README.md /opt/phantompeakqualtools/share/doc/phantompeakqualtools/README.md
COPY --from=builder /tmp/ppqt/LICENSE /opt/phantompeakqualtools/share/licenses/phantompeakqualtools/LICENSE
COPY --from=builder /tmp/spp-source/DESCRIPTION /opt/phantompeakqualtools/share/licenses/spp/DESCRIPTION
COPY --from=builder /usr/share/common-licenses/GPL-2 /opt/phantompeakqualtools/share/licenses/spp/GPL-2
COPY --from=builder /tmp/spp-gcc12.sed /opt/phantompeakqualtools/share/patches/spp-gcc12.sed
COPY --from=builder /tmp/source.txt /opt/phantompeakqualtools/share/provenance/source.txt
COPY --from=builder /tmp/phantompeakqualtools-1.2.2.tar.gz /opt/phantompeakqualtools/share/source/phantompeakqualtools/phantompeakqualtools-1.2.2.tar.gz
COPY --from=builder /tmp/spp-1.14-taffish-gcc12.tar.gz /opt/phantompeakqualtools/share/source/phantompeakqualtools/spp-1.14-taffish-gcc12.tar.gz
COPY docker/make-smoke-fixtures.sh /opt/phantompeakqualtools/share/testdata/make-smoke-fixtures.sh

RUN set -eux; \
    chmod 0755 \
      /usr/local/bin/run_spp.R \
      /opt/phantompeakqualtools/share/testdata/make-smoke-fixtures.sh; \
    dpkg-query -W \
      > /opt/phantompeakqualtools/share/provenance/debian-packages.tsv; \
    Rscript -e "pkgs <- c('spp','caTools','snow','snowfall','bitops','Rsamtools'); versions <- vapply(pkgs, function(x) as.character(packageVersion(x)), character(1)); write.table(data.frame(package=pkgs, version=versions), '/opt/phantompeakqualtools/share/provenance/r-packages.tsv', sep='\t', quote=FALSE, row.names=FALSE)"; \
    Rscript -e "pkgs <- c('spp','caTools','snow','snowfall','bitops','Rsamtools'); stopifnot(all(vapply(pkgs, requireNamespace, logical(1), quietly=TRUE))); stopifnot(as.character(packageVersion('spp')) == '1.14')"; \
    { run_spp.R 2>&1 || true; } \
      | grep -F 'Usage: Rscript run_spp.R <options>' >/dev/null; \
    gawk 'BEGIN { exit(and(16,16)==16 ? 0 : 1) }'; \
    samtools --version | grep -F 'samtools 1.' >/dev/null; \
    zip -v | grep -F 'This is Zip 3.0' >/dev/null; \
    echo "${PPQT_SOURCE_SHA256}  /opt/phantompeakqualtools/share/source/phantompeakqualtools/phantompeakqualtools-${PPQT_VERSION}.tar.gz" \
      | sha256sum -c -; \
    ! find /usr/lib -type f -name '*.a' -print -quit | grep -q .; \
    ! find /usr/lib -type f \( -name 'libasan.so.*' -o -name 'libhwasan.so.*' -o -name 'liblsan.so.*' -o -name 'libtsan.so.*' -o -name 'libubsan.so.*' \) -print -quit | grep -q .; \
    ! ldd /usr/local/lib/R/site-library/spp/libs/spp.so | grep -F 'not found'

WORKDIR /root

ENV TAFFISH_ENV=TAFFISH
ENV TAFFISH_NAME=phantompeakqualtools
