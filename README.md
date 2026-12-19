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

**Analysis tools such as BWA can use the same command and paths.** [Enable access at the original paths](https://welyt.github.io/biopack/lifecycle-en.html#bwa) to read paired FASTQ without manual extraction. In a WGS subset test, BWA alignment records matched exactly.

```bash
bwa mem -t 8 ref.fa raw/R1.fastq.gz raw/R2.fastq.gz
```

[Joint archives and other tools](https://welyt.github.io/biopack/lifecycle-en.html#run) · `biopack-run` prepares selected inputs and removes temporary copies after the command exits.

## <img src="docs/shield.svg" width="38" height="38" align="absmiddle" alt=""> Can I recover everything, even years later?

**For analysis, every read is preserved.** Both FASTQ mates and the BAM matched byte for byte after decompression.

**For delivery, original checksums match.** [Byte-exact archiving](https://welyt.github.io/biopack/lifecycle-en.html#exact) preserves the FASTQ.gz and BAM files themselves. In our WGS subset test, all three SHA-256 checksums matched after offline recovery.

**For long-term storage, restore offline.** Include the [standalone reader](https://welyt.github.io/biopack/lifecycle-en.html#handoff) with the archive and keep the exact reference when required.

## Quick start

Linux x86-64. Run once in Bash to install BioPack and enable access at the original paths. The installer verifies SHA-256 and adds a line to `~/.bashrc`. The current shell is ready immediately.

```bash
curl -fsSL https://welyt.github.io/biopack/install.sh -o install.sh && source ./install.sh
```

Try a WGS pair, verify the archive and restore into a new directory.

```bash
biopack pack R1.fastq.gz R2.fastq.gz -l 1 -b 32 -o wgs.bp -t 8
biopack verify wgs.bp --against R1.fastq.gz --against R2.fastq.gz -t 8
biopack unpack wgs.bp -o restored/ -t 8
```

[Compare compression tools](https://welyt.github.io/biopack/index-en.html#data) · [WGS test](https://welyt.github.io/biopack/wgs-en.html) · [Batch workflows and recovery](https://welyt.github.io/biopack/lifecycle-en.html#views) · [Release notes](https://github.com/welyt/biopack/releases)

## License and support

[Commercial licensing](mailto:weliuyuting@qq.com) · [Issues](https://github.com/welyt/biopack/issues) · [License](LICENSE)
