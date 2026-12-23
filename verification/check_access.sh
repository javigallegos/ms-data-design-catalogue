#!/bin/bash
# Re-check every reference URL in catalog.tsv and report what changed.
# Access status decays. Run this before trusting any `access_verified` date
# more than a few months old.
#
# Usage:  bash verification/check_access.sh [catalog.tsv]
set -u
CAT="${1:-catalog.tsv}"
[ -f "$CAT" ] || { echo "not found: $CAT"; exit 1; }

echo "re-check started: $(date -Is)"
echo

# Hosts worth probing directly, as id<TAB>url
#
# HEAD first, because it is cheap. Some APIs answer HEAD with 4xx and GET with
# 200 - the figshare API is one - so a 4xx is retried as a GET that reads only
# the first bytes before hanging up. Without this the script reports a healthy
# endpoint as broken, and a check that cries wolf is worse than no check.
probe() {
  code=$(curl -sIL --max-time 30 -o /dev/null -w '%{http_code}' "$2" 2>/dev/null)
  case "${code:-000}" in
    40?) code=$(curl -sL --max-time 30 -r 0-0 -o /dev/null -w '%{http_code}' "$2" 2>/dev/null) ;;
  esac
  case "${code:-000}" in
    200|30?) state="REACHABLE" ;;
    000)     state="UNREACHABLE  <-- gateway down" ;;
    40?|50?) state="HTTP ${code}      <-- check" ;;
    *)       state="HTTP ${code}" ;;
  esac
  printf '  %-16s %-34s %s\n' "$1" "$state" "$2"
}

echo "=== control queries (these must succeed, or the network is the problem) ==="
probe control-github "https://github.com"
probe control-zenodo "https://zenodo.org"
echo
echo "=== catalogue endpoints ==="
probe GSE347634   "https://ftp.ncbi.nlm.nih.gov/geo/series/GSE347nnn/GSE347634/suppl/filelist.txt"
probe GSE316688   "https://ftp.ncbi.nlm.nih.gov/geo/series/GSE316nnn/GSE316688/suppl/"
probe GSE204702   "https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE204702"
probe isbi2015    "https://smart-stats-tools.org/lesion-challenge"
probe mslesseg    "https://api.figshare.com/v2/articles/27919209"
probe 3d-mr-ms    "https://lit.fe.uni-lj.si/data/research/resources/3D-MR-MS/3D-MR-MS.pdf"
probe msseg-1     "https://portal.fli-iam.irisa.fr/msseg-challenge/english-msseg-data/"
probe msseg-2     "https://portal.fli-iam.irisa.fr/msseg-2/data/"
probe msseg-2-dua "https://portal.fli-iam.irisa.fr/files/2021/03/OFSEP_MRI_Data_Access_Agreement_MICCAI_2021.pdf"
probe shifts-ms   "https://zenodo.org/api/records/7051658"
probe insight-ms  "https://zenodo.org/api/records/8146426"
probe jacobs-cam  "https://metadata.ega-archive.org/datasets/EGAD50000001023"
probe jacobs-tum  "https://metadata.ega-archive.org/datasets/EGAD50000001173"
probe macnair2025 "https://zenodo.org/records/8338963/files/ms_lesions_snRNAseq_col_data_2023-09-12.txt.gz"
probe macnair-ega "https://metadata.ega-archive.org/datasets/EGAD00001009169"
probe cellxgene   "https://api.cellxgene.cziscience.com/curation/v1/datasets"
echo
echo "=== DOIs in the catalogue (302 = resolves) ==="
grep -oE '10\.[0-9]{4,9}/[^[:space:];]+' "$CAT" | tr -d ',' | sed 's/)$//' | sort -u | while read -r d; do
  code=$(curl -sI --max-time 25 -o /dev/null -w '%{http_code}' "https://doi.org/$d" 2>/dev/null)
  printf '  HTTP %-4s %s\n' "${code:-ERR}" "$d"
done
echo
echo "=== entries whose access_verified is older than 180 days ==="
cutoff=$(date -d '180 days ago' +%Y-%m-%d 2>/dev/null || date -v-180d +%Y-%m-%d)
awk -F'\t' -v c="$cutoff" 'NR>1 && $14 != "" && $14 < c {printf "  %-18s verified %s  (%s)\n", $1, $14, $13}' "$CAT"
echo
echo "re-check finished: $(date -Is)"
echo "Update catalog.tsv for anything that changed, and move its access_verified date."
