# BioPack

[Documentation](https://welyt.github.io/biopack/index-en.html) · [Downloads](https://github.com/welyt/biopack/releases/latest) · [简体中文](README.zh-CN.md)

BioPack is a command-line tool for compressing FASTQ files and archiving BAM files
on Linux x86-64. It runs locally. You can restore a single sample from a project
or read archived FASTQ files through familiar paths with an optional Bash integration.

## Quick start

Download the installer and review it before running it. It checks the binary's
SHA-256 and installs it under your home directory.

```bash
curl -fsSL https://welyt.github.io/biopack/install.sh -o install.sh
bash install.sh
export PATH="$HOME/.local/bin:$PATH"
```

Pack a read pair, verify both mates against the originals, then restore them.

```bash
biopack pack R1.fastq.gz R2.fastq.gz -o reads.bp -t 8
biopack verify reads.bp --against R1.fastq.gz --against R2.fastq.gz -t 8
biopack unpack reads.bp -o restored/ -t 8
```

Keep the originals until you have checked recovery. FASTQ verification compares
the decompressed bytes. A rebuilt gzip file can have a different checksum.

## Choosing a reference

The example above creates a self-contained archive. Add `-r human` if you have
installed the human reference separately. BioPack samples the input to decide
whether to use it. Check `biopack info reads.bp --json` and keep the exact
reference if recovery requires it.

| Paired FASTQ benchmark | Result |
| --- | ---: |
| Inputs where automatic selection matched the smaller archive | 9 of 9 |
| Self-contained archives | 4 |
| Archives requiring the reference | 5 |

We compared complete archives using both reference-free and forced-reference modes on the same
inputs, using eight CPUs. Automatic selection takes extra time and can choose
differently on other libraries. Reference storage and indexes are excluded.

[Performance data](https://welyt.github.io/biopack/index-en.html#data) ·
[Batch workflows and recovery](https://welyt.github.io/biopack/lifecycle-en.html) ·
[Release notes](https://github.com/welyt/biopack/releases)

## License and support

[Apache 2.0](LICENSE) · [Issues](https://github.com/welyt/biopack/issues) ·
[Deployment support](mailto:weliuyuting@qq.com)
