# BioPack

[Visual guide](https://welyt.github.io/biopack/guide-en.svg) · [Documentation](https://welyt.github.io/biopack/index-en.html) · [Downloads](https://github.com/welyt/biopack/releases/latest) · [简体中文](README.zh-CN.md)

BioPack compresses FASTQ and BAM losslessly. Follow one WGS sample from archiving through analysis and recovery.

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

**BWA can use the same command and paths.** [Enable access at the original paths](https://welyt.github.io/biopack/lifecycle-en.html#bwa) to read paired FASTQ without manual extraction. In a WGS subset test, the alignment records matched exactly.

```bash
bwa mem -t 8 ref.fa raw/R1.fastq.gz raw/R2.fastq.gz
```

For unsupported tools or joint archives, restore the files first.

## <img src="docs/shield.svg" width="38" height="38" align="absmiddle" alt=""> Can I recover everything, even years later?

**Restored data matched byte for byte.** We compared both FASTQ mates and the BAM after decompression. Keep the originals if delivery requires identical compressed file checksums.

**For long-term storage**, keep a separate backup and the reader. Test recovery periodically. Reference-based archives need the exact reference. [See the handoff checklist](https://welyt.github.io/biopack/lifecycle-en.html#handoff)

## Quick start

Linux x86-64. The installer checks SHA-256 and leaves Bash settings unchanged by default. To run BWA at the original paths, replace `bash install.sh` with `source ./install.sh --views` and follow the [archiving example](https://welyt.github.io/biopack/lifecycle-en.html#bwa).

```bash
curl -fsSL https://welyt.github.io/biopack/install.sh -o install.sh
bash install.sh
export PATH="$HOME/.local/bin:$PATH"
```

Try a WGS pair, verify the archive and restore into a new directory.

```bash
biopack pack R1.fastq.gz R2.fastq.gz -l 1 -b 32 -o wgs.bp -t 8
biopack verify wgs.bp --against R1.fastq.gz --against R2.fastq.gz -t 8
biopack unpack wgs.bp -o restored/ -t 8
```

[Compare compression tools](https://welyt.github.io/biopack/index-en.html#data) · [WGS test](https://welyt.github.io/biopack/wgs-en.html) · [Batch workflows and recovery](https://welyt.github.io/biopack/lifecycle-en.html#views) · [Release notes](https://github.com/welyt/biopack/releases)

## License and support

[Apache 2.0](LICENSE) · [Issues](https://github.com/welyt/biopack/issues) · [Deployment support](mailto:weliuyuting@qq.com)
