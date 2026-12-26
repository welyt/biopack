# BioPack

[Visual guide](https://welyt.github.io/biopack/guide-en.svg) · [Documentation](https://welyt.github.io/biopack/index-en.html) · [Downloads](https://github.com/welyt/biopack/releases/latest) · [简体中文](README.zh-CN.md)

BioPack is commercial software for lossless FASTQ and BAM compression. **Free for academic use.** Businesses can [request a free 30-day trial](https://welyt.github.io/biopack/index-en.html#trial).

## <img src="docs/archive.svg" width="38" height="38" align="absmiddle" alt=""> How much smaller can gzipped FASTQ get?

![FASTQ.gz savings of 65% without a reference and 83% with one](docs/wgs-en.svg)

<details>
<summary>See savings for BAM and joint archives</summary>

| Space saved | No ref. | With ref. |
|---|---:|---:|
| FASTQ.gz | 65% | 83% |
| BAM | 48% | 80% |
| Both | 72% | 89% |

Keeping FASTQ.gz + BAM together? `pack --bundle` reuses shared reads. With a reference, this saved **38%** over separate archives for this sample.

</details>

## <img src="docs/shell.svg" width="38" height="38" align="absmiddle" alt=""> Can I keep using my analysis pipeline?

**Keep your BWA command and file paths.** After the default install, run [`biopack pack raw/`](https://welyt.github.io/biopack/lifecycle-en.html#bwa) to read paired FASTQ at the original paths. In a WGS subset test, BWA alignment records matched exactly.

```bash
bwa mem -t 8 ref.fa raw/R1.fastq.gz raw/R2.fastq.gz
```

[Joint archives and other tools](https://welyt.github.io/biopack/lifecycle-en.html#run) · `biopack-run` streams supported inputs or prepares temporary files automatically.

## <img src="docs/shield.svg" width="38" height="38" align="absmiddle" alt=""> Can I recover everything, even years later?

**For analysis, every read is preserved.** Both FASTQ mates and the BAM matched byte for byte after decompression.

**Verify before freeing space.** Directory archives keep originals for [rollback](https://welyt.github.io/biopack/lifecycle-en.html#exact) by default. Check an independent backup before using `release-originals` to reclaim space.

**For long-term storage, restore offline.** Include the [standalone reader](https://welyt.github.io/biopack/lifecycle-en.html#handoff) with the archive and keep the exact reference when required.

## Quick start

Linux x86-64. [BioPack selects references automatically. Human T2T is installed by default. Other references may download on demand.](https://welyt.github.io/biopack/lifecycle-en.html#genomes) Run once in Bash to install BioPack and enable access at the original paths. The installer verifies SHA-256 and adds a line to `~/.bashrc`. The current shell is ready immediately.

```bash
curl -fsSL https://welyt.github.io/biopack/install.sh -o install.sh && source ./install.sh
```

Try a WGS pair, verify the archive and restore into a new directory.

```bash
biopack pack R1.fastq.gz R2.fastq.gz -l 1 -b 32 -o wgs.bp -t 8
biopack verify wgs.bp --against R1.fastq.gz --against R2.fastq.gz -t 8
biopack unpack wgs.bp -o restored/ -t 8
```

Run `biopack pack project/ --slurm` to schedule samples on a cluster. [Concurrency and reference requirements](https://welyt.github.io/biopack/lifecycle-en.html#cluster)

[Compare compression tools](https://welyt.github.io/biopack/index-en.html#data) · [WGS test](https://welyt.github.io/biopack/wgs-en.html) · [Batch workflows and recovery](https://welyt.github.io/biopack/lifecycle-en.html#views) · [Release notes](https://github.com/welyt/biopack/releases)

## License and support
Noncommercial research and teaching are free. Business trials require written approval. Production use by businesses requires a commercial license. Existing archives can always be verified and restored free of charge. Earlier licenses remain in effect.

[Commercial licensing](mailto:weliuyuting@qq.com) · [Issues](https://github.com/welyt/biopack/issues) · [License](LICENSE)
