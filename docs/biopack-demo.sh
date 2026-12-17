#!/usr/bin/env bash
# Offline exercise. Only creates files in a fresh private directory.
set -euo pipefail
umask 077
if (( $# )); then echo 'Usage: bash biopack-demo.sh (synthetic data only)' >&2; exit 2; fi
for cmd in biopack gzip awk cmp sha256sum mktemp wc; do
  command -v "$cmd" >/dev/null || { echo "Required command unavailable: $cmd" >&2; exit 1; }
done
work=$(mktemp -d ./biopack-demo.XXXXXXXX)
echo "Synthetic paired FASTQ exercise in $work"
cd "$work"
trap 'echo "Stopped before completion. Inspect the last step in $PWD and retry in a fresh directory." >&2' ERR
mkdir reads
step() { printf '\n[%d/6] %s  (+%ds)\n' "$1" "$2" "$SECONDS"; }
step 1 'Generate 4096 synthetic pairs'
for mate in 1 2; do
  awk -v m="$mate" 'BEGIN {
    srand(42+m)
    for (i=1;i<=4096;i++) {
      s=q=""
      for (j=1;j<=100;j++) {
        s=s substr("ACGT",int(4*rand())+1,1)
        q=q (rand()<0.95 ? "I" : "F")
      }
      printf "@demo%d/%d\n%s\n+\n%s\n",i,m,s,q
    }
  }' | gzip -n >"reads/demo_R$mate.fastq.gz"
done
step 2 'Estimate storage and write estimate.html'
biopack estimate -t 8 reads/demo_R{1,2}.fastq.gz --html-report estimate.html >estimate.json
step 3 'Plan and archive without replacing originals'
biopack batch -t 8 reads -o archives --dry-run --summary plan.json >plan.log
biopack batch -t 8 reads -o archives --summary batch.json >batch.log
archive=archives/demo_R1.fastq.gz.bp
step 4 'Audit against the originals'
biopack batch -t 8 reads -o archives --audit --summary audit.json >audit.log
step 5 'Create and verify a portable recovery kit'
biopack recovery -t 8 "$archive" --include-archive -o kit >handoff.json
# Capture the creation-time pin, never derive trust from the received kit.
pin=$(awk -F'"' '{for (i=1;i<=NF;i++) if ($i=="save_separately_sha256sums_digest") print $(i+2)}' handoff.json)
[[ $pin =~ ^[a-f0-9]{64}$ ]] || { echo 'Missing trusted manifest digest' >&2; exit 1; }
biopack recovery-check -t 8 kit --trusted-sha256 "$pin" --verify >check.json
step 6 'Restore from the kit and compare each mate byte for byte'
biopack unpack -t 8 --raw -o restored kit/archive.bp
for mate in 1 2; do
  gzip -dc "reads/demo_R$mate.fastq.gz" | cmp - "restored/demo_R$mate.fastq"
done
sha256sum restored/demo_R{1,2}.fastq >restored.sha256
stored=$(cat reads/demo_R{1,2}.fastq.gz | wc -c)
size=$(wc -c <"$archive")
printf 'PASS   Both mates matched. Synthetic exercise only.\n'
awk -v s="$stored" -v a="$size" 'BEGIN{printf "FASTQ.gz %.0f bytes | archive %.0f bytes | reduction %.2f%% (archive only)\n",s,a,100*(1-a/s)}'
printf 'Open %s/estimate.html for the estimate. Review %s/audit.json in the offline report viewer.\n' "$work" "$work"
