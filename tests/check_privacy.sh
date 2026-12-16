#!/usr/bin/env bash
# Check file names only. No sample data or bioinformatics tools are needed.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"

for name in .env .env.local .env.production results/subfolder/plot.png \
    search_SRA/results/data.csv genes_lists/local/hallmarks.xlsx \
    my_variants.xlsx data/variants.xlsx variants.vcf.gz variants.vcf.gz.tbi \
    data/variants.bcf.csi result.{bed,bim,fam,log} result_king.{kin,kin0,seg.gz} \
    data/result.pgen data/result.psam data/result.pvar.zst; do
    git check-ignore --no-index -q -- "$name" || {
        echo "Expected Git to ignore $name" >&2
        exit 1
    }
done

for name in .env.example results/.gitkeep genes_lists/README.md environment.genomics.yml; do
    if git check-ignore --no-index -q -- "$name"; then
        echo "Unexpected ignore rule for $name" >&2
        exit 1
    fi
done
