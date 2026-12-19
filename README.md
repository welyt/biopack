# BioPack

[Documentation](https://welyt.github.io/biopack/index-en.html) · [Downloads](https://github.com/welyt/biopack/releases/latest) · [简体中文](README.zh-CN.md)

BioPack compresses FASTQ and archives BAM locally on Linux x86-64.

- **Running out of disk space?** In a test of 14 paired FASTQ datasets, 15.80 GB of gzip files fit into 5.07 GB of self-contained archives.
- **Rerunning one sample?** Restore just its directory instead of unpacking the whole project.
- **Scripts expect the original paths?** Optional Bash readers let supported tools read archived FASTQ at those paths.
- **Ready to remove the originals?** Verify both mates byte for byte against the decompressed originals first.

Most test inputs used fast gzip compression (`gzip -1`). [Check the benchmark](https://welyt.github.io/biopack/index-en.html#data) and test a representative sample from your own project.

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

In 9 of 9 tests, automatic selection matched the smaller of the reference-free
and forced-reference archives. Sampling adds time and results vary by library.

[Performance data](https://welyt.github.io/biopack/index-en.html#data) ·
[Batch workflows and recovery](https://welyt.github.io/biopack/lifecycle-en.html) ·
[Release notes](https://github.com/welyt/biopack/releases)

## License and support

[Apache 2.0](LICENSE) · [Issues](https://github.com/welyt/biopack/issues) ·
[Deployment support](mailto:weliuyuting@qq.com)
