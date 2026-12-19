# BioPack

[Documentation](https://welyt.github.io/biopack/index-en.html) · [Downloads](https://github.com/welyt/biopack/releases/latest) · [简体中文](README.zh-CN.md)

BioPack compresses FASTQ and BAM losslessly. Pass the three matching WGS files to `pack --bundle` to reuse reads shared by FASTQ and BAM. Retrieve just the file you need for reanalysis.

| Files | Saved without a reference | Saved with a reference | How to reuse them | What you recover |
|---|---:|---:|---|---|
| FASTQ.gz | 65% | 83% | Keep the same paths with `zcat` after Bash setup | Both FASTQ files after decompression |
| BAM | 48% | 80% | Restore a BAM for downstream tools | Header and all records |
| FASTQ.gz + BAM | 72% | 89% | Extract the BAM on its own | Both FASTQ mates and the decompressed BAM content |

[One human WGS sample](https://welyt.github.io/biopack/wgs-en.html) · 8 million gzipped read pairs (`gzip -1`) and the BAM derived from them. With a reference, joint packing used **38% less space** than separate archives. Excludes shared references and indexes. Results vary.

Keep the matching reader and any required reference. Retain original compressed files if you need their exact checksums.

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
[Joint archive example](https://welyt.github.io/biopack/wgs-en.html) · [Batch workflows and recovery](https://welyt.github.io/biopack/lifecycle-en.html#views) ·
[Release notes](https://github.com/welyt/biopack/releases)

## License and support

[Apache 2.0](LICENSE) · [Issues](https://github.com/welyt/biopack/issues) ·
[Deployment support](mailto:weliuyuting@qq.com)
