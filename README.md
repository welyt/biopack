# BioPack · Lossless FASTQ compression and BAM archiving for Linux

[Install](#install) · [Estimate savings](https://welyt.github.io/biopack/index-en.html#estimate) · [Request a commercial quote](https://welyt.github.io/biopack/index-en.html#commercial) · [简体中文](README.zh-CN.md)

BioPack is an NGS storage optimization and data lifecycle management platform. Compress paired FASTQ files with or without a reference, archive BAM files, and verify recovery on your own Linux server.
[Workflow guide](https://welyt.github.io/biopack/lifecycle-en.html) · [Local report viewer](https://welyt.github.io/biopack/lifecycle-en.html#review)

## Design philosophy

**Compress more. Work as usual. Restore anytime.**

Months after archiving a sample, a team may need to rerun the same analysis. Our goal is transparent access through familiar file paths, so moving data into storage requires fewer changes to existing scripts.

Compression, speed and resource use determine storage costs. Trust comes from being able to restore and check the data yourself. With BioPack 6.2, keep the originals, restore one sample and verify its contents before migrating more projects. For reference-based archives, keep the matching reference too.

**Measured in 6.1**　Packing and publishing views was **2.16×** as fast as
6.0.0. Sequential gzip reads of both mates were **1.77×** as fast. Archive
sizes matched. Peak read RSS rose from 0.77 to 3.10 GiB. Totals cover five
reference-free FASTQ inputs of eight million pairs each, two alternating rounds.
[Methods and limits](https://welyt.github.io/biopack/lifecycle-en.html#view-measurements)

## New in 6.2

Preview a mixed project and recover a sample by path. Use fresh paths, pause access before switching views and keep originals. Directory packing preserves BAM and index bytes. FASTQ.gz verification normally covers decompressed content. Use directory mode with `--fast` to preserve original gzip bytes.

The local library name `human` refers to T2T-CHM13v2.0 (UCSC hs1). Downloads exclude references and indexes. Eligible mixed directories can try a local human reference automatically. Use `--self-contained` for independent recovery. Check `restore_reference.required` with `info` and retain the exact reference if required.

Field compression for external references and embedded templates is enabled by default. Compatible reference indexes can be reused. A second paired FASTQ trial can avoid selecting a larger reference archive for libraries such as RNA. Packing may take longer and savings vary.

```bash
biopack pack project/ --view-dir preview/ --self-contained -o project.bp -t 8
biopack info project.bp --json
biopack unpack project.bp -p S001 -o restored/ -t 8
```

## Quick start

After installing 6.2.0, run a synthetic batch and inspect `demo/index.html`.

```bash
biopack doctor --demo -t 8 -o demo
```

Run `biopack server` for the built-in browser console. On your computer, run
the printed SSH command, open the displayed address and paste the desired role key.
The console uses loopback and runs without Python, a database service or VS Code.

[Download 6.2](https://github.com/welyt/biopack/releases/tag/v6.2.0).
Choose `biopack` for the full CLI, recovery and browser console.
Choose `biounpack` for standalone decoding and selective project recovery.
Use `SHA256SUMS` to check either executable.
[Download the guide, sample sheet and pipeline templates](https://welyt.github.io/biopack/lifecycle-en.html#production).

```bash
biopack pack demo/reads -o project.bp --verify -t 8
biopack info project.bp --tree
biopack unpack project.bp -p demo_R1.fastq.gz -o copy.fastq.gz -t 8
biopack pack demo/reads --split -o library -t 8
biopack verify library --audit -t 8
```

A directory produces one archive by default. Use `--split` for separate
sample archives. Select a file, folder or quoted wildcard with `-p`.

## Read archived FASTQ at its original path

Optional Bash integration takes effect immediately and in future shells
that load `~/.bashrc`. Try it on a copy of one FASTQ.gz pair in a dedicated
directory. Stop readers and writers before switching or restoring paths.

```bash
curl -fsSL https://welyt.github.io/biopack/install.sh -o install.sh
source ./install.sh --views
biopack pack /data/S001 --view -t 8 -o /archive/S001.bp
biopack doctor --view /archive/S001.bp
zcat /data/S001/S001_R1.fastq.gz | head
seqkit stats /data/S001/*.fastq.gz
biopack unpack /archive/S001.bp --restore -t 8
```

For an existing regular paired archive, use `biopack pack R1.fq.gz R2.fq.gz --view-dir live --reuse -o existing.bp`
with matching originals. Bucket archives are excluded. New views use Stored
gzip on demand. The stream may grow. Normal unpack still compresses gzip.
Doctor probes both prefixes. Run `biounpack existing.bp --check -t 8` for a
full offline check, adding `-r` with the exact reference when required.

Originals remain available for rollback and still occupy space. Keep the archive,
view link and state directory. Automatic access applies to configured Bash
readers with explicit paths. Test your tools first.
[Setup, limits and removal](https://welyt.github.io/biopack/lifecycle-en.html#views)



Our goal is to build **the best NGS data compression software**.

## 4.17.0 matched FASTQ benchmarks

| BioPack mode | Peer | Shared passes | Size saved | Pack speed | Restore speed |
|---|---|---:|---:|---:|---:|
| **Forced reference** | Qzip | 6/9 | **27.93%** | **2.29×** | **2.48×** |
| Reference supplied, Auto | Qzip | 6/9 | 27.93% | 1.67× | 2.41× |
| **Reference-free Auto** | SPRING2 | 14/14 | **9.03%** | **4.39×** | 1.33× |
| Reference-free Auto | Qzip | 13/14 | 26.58% | 1.12× | **5.06×** |
| Reference-free Auto | DSRC | 14/14 | 51.77% | 0.40× | 0.33× |
| Reference-free Auto | Zstd | 14/14 | 61.91% | 0.40× | 0.40× |

8 CPUs and 64 GiB per job. BioPack L1, 32 MiB, `-t 8`. Totals use shared
passes per row. Speeds above 1 favor BioPack. Restore outputs plain FASTQ.
On six reference inputs, archives totaled 1.874 GB versus 2.600 GB for Qzip,
excluding references and indexes. BioPack passed all 14 reference-free and nine
reference-supplied cases. Qzip exited on three reference inputs and missed one
reference-free digest. DSRC and Zstd were faster. Single project runs with uncontrolled caches.

[Full results and conditions](https://welyt.github.io/biopack/index-en.html#data) · [Aggregate CSV](docs/fastq-4.17.csv) · [Discuss deployment](https://welyt.github.io/biopack/index-en.html#commercial)

**Plan, migrate and verify the handoff.** Use `estimate` to model cost, `batch`
to pair and retry, `migrate` to keep originals and produce a manifest, and
`recovery` to export an offline kit. See the commands below.

## What happens after compression?

Based on public CLI guides. A dash means the cited guide does not describe an equivalent built-in workflow. Other versions or scripts may offer it. Guides can differ from timed versions.

| Task | BioPack 4.17 | SPRING2 | Qzip | DSRC | Zstd | samtools |
|---|---|---|---|---|---|---|
| Reference-free FASTQ | Paired | Paired / grouped | File list | Single file | Byte stream | — |
| Reference compression | FASTQ / BAM | — | FASTQ | — | — | CRAM |
| Integrity checks | Compare with originals | Channel CRC32 | valid --deep | Optional CRC32 | zstd -t | Header / EOF |
| Partial access | FASTQ read range | — | — | — | — | Indexed regions |
| Sample and model cost | estimate · HTML | — | — | — | — | — |
| Keep originals and verify migration | migrate · migration-check | — | — | — | — | — |
| Pair, retry and audit missing jobs | batch --audit | — | — | — | — | — |
| Build and check a recovery kit | recovery · recovery-check | — | — | — | — | — |
| Read via original paths and roll back | Optional tools¹ | — | — | — | — | — |

¹ Original-path access needs the optional tools, a dedicated pair directory and compatible dynamic programs launched with biopack-job. Keep backups and rehearse rollback. Retain matching references when required and the full CLI for bucket archives.

[SPRING2](https://spring2.readthedocs.io/en/latest/user/DECOMPRESSION/) · [Qzip](https://github.com/NGDC-GSA/Qzip) · [DSRC](https://github.com/refresh-bio/DSRC) · [Zstd](https://github.com/facebook/zstd/blob/v1.5.4/programs/zstd.1) · [samtools](https://www.htslib.org/doc/samtools-view.html) · [quickcheck](https://www.htslib.org/doc/samtools-quickcheck.html)

## New in 4.17

Auto now overlaps more work during dictionary training, quality encoding
and eligible reference comparisons. The compute budget scales with the
requested thread count. For example, `-t 8` allows up to 16 compute workers.
Keep the CPU allocation fixed when comparing versions.

```bash
biopack pack -t 8 -o reads.bp R1.fastq.gz R2.fastq.gz
biopack verify -t 8 --against R1.fastq.gz --against R2.fastq.gz reads.bp
```

Auto samples both mates to choose a self-contained encoding. Supply
`--reference genome.fa` to compare reference coding with self-contained
Auto on eligible pairs. The decision uses a prefix, so results vary by library.
Use `--mode fast` for limited scratch space or a shorter packing time.
For additional field compression on BAM or reference FASTQ, use `--size-first`.

Auto can use tens of GiB of RAM and temporary storage. Keep the full
`biopack` executable for bucket archives and any required external references.
Use `--report run.json` to inspect the selected strategy and restore requirements.

## WGS results

| Archive | Compression | When to use it |
|---|---:|---|
| FASTQ with a reference | **34.14×** | Your team maintains a shared reference and can retain it for recovery. |
| FASTQ without a reference | **14.96×** | You need a self-contained archive for transfer or long-term storage. |
| BAM with a reference | **4.42×** | You already have alignments and want to preserve headers and records. |

BioPack 3.0 project measurements on one WGS library. Both FASTQ ratios use the same uncompressed paired reads. The BAM ratio uses the original BAM from a subset of that library. Shared references and indexes are excluded. Results vary by library.

**Recovery was verified.** Both restored FASTQ mates matched the original SHA-256, byte count and record count after decompression. The decoded BAM matched byte for byte. Rebuilt gzip and BGZF containers may differ.

Start with one representative pair of files. [Check the results](https://welyt.github.io/biopack/wgs-en.html) or [download the Linux package](https://github.com/welyt/biopack/releases/latest).

## Install

Static Linux x86-64 executable. No system glibc, Python, Conda or sudo required.

```bash
bash -o pipefail -c 'curl -fsSL https://welyt.github.io/biopack/install.sh | bash' && export PATH="$HOME/.local/bin:$PATH"
```

The installer checks SHA-256 and retains managed 3.0.0, 4.x, 5.x and prior 6.x readers. For offline use, get [biopack + SHA256SUMS](https://github.com/welyt/biopack/releases/tag/v6.2.0) and run the following.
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

Estimates use a prefix. Add --reference genome.fa to compare both strategies. With --timing-from prior.json, a matching 6.0 pack --json run supplies the encoding rate. Use a comparable library and machine. Migration leaves both originals in place and writes a manifest after verification. Keep originals until an independent restore succeeds. Store the archive, recovery kit and trusted digest separately.

## Archive a directory

```bash
biopack batch -t 8 reads -o archives --dry-run
biopack batch -t 8 reads -o archives --jobs 2 --retries 1
biopack batch -t 8 reads -o archives --audit
```

Use separate directories with R1/R2 or R1_001/R2_001 FASTQ pairs and BAM files. Reruns verify completed items. The command exits with an error on missing mates, symlinks or failed checks.

## Optional tools and limits

The embedded FASTQ view runtime supports Linux x86-64. Use the full CLI for view management and rollback.

Keep matching references. Restored gzip/BGZF container bytes may differ. This distribution excludes system mounts, S3 and encryption.

## Licensing

**Academic research and teaching** are free. Download directly.

**Planning a rollout?** [Request a quote](mailto:weliuyuting@qq.com?subject=BioPack%20commercial%20license%20request) at weliuyuting@qq.com for a separate commercial agreement. Tell us which formats you store, where BioPack would run and what you need to verify before migration. No sample files needed.

BioPack 6.2.0 remains available under [Apache 2.0](LICENSE), including commercial use without a license fee.

[Report an issue](https://github.com/welyt/biopack/issues) with your version, OS and sanitized steps. Never share sequencing data, credentials or identifying paths.

## Offline handoff in 6.1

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

[Third-party licenses and notices](https://welyt.github.io/biopack/THIRD-PARTY.txt)
