# BioPack · Lossless FASTQ and BAM compression

**34.14× compression on paired WGS FASTQ with a reference.** BioPack kept every read name, base, quality score and mate in order. Pack and verify on your own Linux machines, with no data upload.

[Install](#install) · [Estimate savings](https://welyt.github.io/biopack-releases/index-en.html#estimate) · [Request a commercial quote](https://welyt.github.io/biopack-releases/index-en.html#commercial) · [简体中文](README.zh-CN.md)

## New in 4.14

For long-term storage of local paired FASTQ files, try
`biopack pack --mode compact -t 8 -b 32 --json -o reads.bp R1.fastq.gz R2.fastq.gz`.
For eligible pairs, BioPack samples up to 131,072 reads per mate to decide
which strategy to try first. It can stop after a substantial reduction in
complete archive size. A skipped strategy could produce a smaller file.
Add `--compact-exhaustive` to try all eligible strategies. The JSON report
lists sizes and skipped trials under `details.comparison`. Keep the full CLI
to restore any winning format. If `dictionary` wins on a representative
pair, use `--mode compact --learned-dictionary` to train just that model
on subsequent pairs. A different library may favour a different model.

Compact mode may read the inputs several times and use tens of GiB of RAM
and temporary disk space. We tested with 64 GiB of RAM. For routine jobs
use `biopack pack` or `--size-first` to avoid these additional full passes.

## WGS results

| Archive | Compression | When to use it |
|---|---:|---|
| FASTQ with a reference | **34.14×** | Your team maintains a shared reference and can retain it for recovery. |
| FASTQ without a reference | **14.96×** | You need a self-contained archive for transfer or long-term storage. |
| BAM with a reference | **4.42×** | You already have alignments and want to preserve headers and records. |

BioPack 3.0 project measurements on one WGS library. Both FASTQ ratios use the same uncompressed paired reads. The BAM ratio uses the original BAM from a subset of that library. Shared references and indexes are excluded. Results vary by library.

**Recovery was verified.** Both restored FASTQ mates matched the original SHA-256, byte count and record count after decompression. The decoded BAM matched byte for byte. Rebuilt gzip and BGZF containers may differ.

Start with one representative pair of files. [Check the results](https://welyt.github.io/biopack-releases/wgs-en.html) or [download the Linux package](https://github.com/welyt/biopack-releases/releases/latest).

## Install

Static Linux x86-64 executable. No system glibc, Python, Conda or sudo required.

```bash
bash -o pipefail -c 'curl -fsSL https://welyt.github.io/biopack-releases/install.sh | bash' && export PATH="$HOME/.local/bin:$PATH"
```

The installer checks SHA-256 and retains managed 3.0.0 and 4.0.0 readers. For offline use, get [biopack + SHA256SUMS](https://github.com/welyt/biopack-releases/releases/tag/v4.14.0) and run the following.
```bash
sha256sum --ignore-missing -c SHA256SUMS && chmod +x biopack && ./biopack --version
```

## From sampling to migration

```bash
biopack estimate -t 8 R1.fastq.gz R2.fastq.gz --html-report estimate.html
biopack migrate -t 8 R1.fastq.gz R2.fastq.gz --archive sample.bp --dry-run
biopack migrate -t 8 R1.fastq.gz R2.fastq.gz --archive sample.bp
biopack migration-check sample.bp.verified.json
biopack recovery -t 8 sample.bp -o reader-kit
biopack unpack -t 8 --raw -o restored sample.bp
```

Estimates use a prefix. Add --reference genome.fa to compare both strategies. With --timing-from prior.json, a matching 4.14 pack --json run supplies the encoding rate. Use a comparable library and machine. Migration leaves both originals in place and writes a manifest after verification. Keep originals until an independent restore succeeds. Store the archive, recovery kit and trusted digest separately.

## Archive a directory

```bash
biopack batch -t 8 reads -o archives --dry-run
biopack batch -t 8 reads -o archives --jobs 2 --retries 1
biopack batch -t 8 reads -o archives --audit
```

Use separate directories with R1/R2 or R1_001/R2_001 FASTQ pairs and BAM files. Reruns verify completed items. The command exits with an error on missing mates, symlinks or failed checks.

## Optional tools and limits

The static CLI includes bucket packing and template training. Both tarballs include the standalone biounpack reader for logical bytes from ordinary single-file and paired archives. Use the full CLI for bundles, bucket archives and gzip output. Download the tools bundle for in-place migration. In-place migration requires a dedicated pair directory and compatible dynamic readers launched with biopack-job. A brief path interruption is possible. Rehearse rollback first.

Keep matching references. Restored gzip/BGZF container bytes may differ. This distribution excludes system mounts, S3 and encryption.

## Licensing

**Academic research and teaching** are free. Download directly.

**Planning a rollout?** [Request a quote](mailto:weliuyuting@qq.com?subject=BioPack%20commercial%20license%20request) at weliuyuting@qq.com for a separate commercial agreement. Tell us which formats you store, where BioPack would run and what you need to verify before migration. No sample files needed.

BioPack 4.14.0 remains available under [Apache 2.0](LICENSE), including commercial use without a license fee.

[Report an issue](https://github.com/welyt/biopack-releases/issues) with your version, OS and sanitized steps. Never share sequencing data, credentials or identifying paths.

## Offline handoff in 4.14

```bash
biopack recovery -t 8 reads.bp --include-archive -o portable
biopack recovery-check -t 8 portable --trusted-sha256 DIGEST --verify
```

Keep the printed SHA-256 of SHA256SUMS separately and replace DIGEST with it
on the receiving system. Use a trusted installed BioPack for the check.
Include the exact FASTA at kit creation with --reference when required.
The portable kit contains a full copy of your data. Without --include-archive,
supply the separate file with --archive when checking.

For storage planning, use estimate --months 36 --migration-cost 100.
For batch tracking, add --summary run.json outside both directory trees.
Use list reads.bp --redundancy 250000 --json to model sequence reuse.
