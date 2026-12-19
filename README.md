# BioPack

[Visual guide](https://welyt.github.io/biopack/guide-en.svg) · [Documentation](https://welyt.github.io/biopack/index-en.html) · [Downloads](https://github.com/welyt/biopack/releases/latest) · [简体中文](README.zh-CN.md)

BioPack compresses FASTQ and BAM losslessly. We tested one human whole-genome sequencing (WGS) sample with 8 million read pairs and the BAM generated from those reads.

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

[Test conditions](https://welyt.github.io/biopack/wgs-en.html) · Inputs used `gzip -1`. Sizes exclude shared references and indexes. Savings vary by library and gzip settings.

## <img src="docs/shell.svg" width="38" height="38" align="absmiddle" alt=""> Can I keep using my analysis pipeline?

**Supported tools can keep the same commands and paths.** After [enabling Bash readers](https://welyt.github.io/biopack/lifecycle-en.html#views) for this FASTQ pair, we read both mates with the original `zcat` command without manual extraction.

For unsupported tools, restore FASTQ.gz or BAM first, then run your usual pipeline.

## <img src="docs/shield.svg" width="38" height="38" align="absmiddle" alt=""> Can I recover everything, even years later?

**We verified lossless recovery on this sample.** Read names, sequences, qualities and order matched. The decompressed BAM matched byte for byte. Compressed file checksums can change.

**For long-term storage**, keep a separate backup, save the matching reader and periodically test recovery. Reference-based archives also need the exact reference.

## Quick start

Linux x86-64. Review the installer before running it. It checks the binary’s SHA-256.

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

[Compare compression tools](https://welyt.github.io/biopack/index-en.html#data) ·
[WGS test](https://welyt.github.io/biopack/wgs-en.html) · [Batch workflows and recovery](https://welyt.github.io/biopack/lifecycle-en.html#views) ·
[Release notes](https://github.com/welyt/biopack/releases)

## License and support

[Apache 2.0](LICENSE) · [Issues](https://github.com/welyt/biopack/issues) ·
[Deployment support](mailto:weliuyuting@qq.com)
