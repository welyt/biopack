#!/usr/bin/env bash
#SBATCH --job-name=biopack-archive
#SBATCH --cpus-per-task=8
#SBATCH --mem=64G
#SBATCH --output=biopack-%j.log
set -euo pipefail
umask 077
input=${1:?Usage: sbatch archive.sbatch READS ARCHIVES REPORTS}
output=${2:?Provide an archive directory outside READS}
reports=${3:?Provide a report directory outside READS and ARCHIVES}
threads=${SLURM_CPUS_PER_TASK:?Submit with sbatch}
bp=${BIOPACK_BIN:-biopack}
run="$reports/run-${SLURM_JOB_ID:?}"
# Keep reports separate from sources and archives, even on retries.
src=$(realpath -e -- "$input")
dst=$(realpath -m -- "$output")
work=$(realpath -m -- "$run")
for tree in "$src" "$dst";do
  if [[ $work/ == "$tree/"* || $tree/ == "$work/"* ]];then
    echo "Use separate trees for reads, archives and reports" >&2
    exit 2
  fi
done
mkdir -p -- "$reports"
mkdir -- "$run"
batch(){ "$bp" batch -t "$threads" -o "$dst" "$@" -- "$src"; }
batch --dry-run --summary "$run/plan.json" > "$run/plan.jsonl"
batch --retries 1 --summary "$run/batch.json" > "$run/batch.jsonl"
batch --audit --summary "$run/audit.json" > "$run/audit.jsonl"
printf 'Audit passed. Review %s/audit.json and test recovery before retiring originals.\n' "$run"
