# BioPack

[Documentation](https://welyt.github.io/biopack/index-en.html) · [Downloads](https://github.com/welyt/biopack/releases/latest) · [简体中文](README.zh-CN.md)

BioPack is a lossless compression tool for FASTQ and BAM files.

- **Save disk space.** Shrink FASTQ files even when they’re already gzipped.
- **Keep every read.** Restore sequences, quality scores and read order exactly.
- **Rerun one sample.** Retrieve its files without unpacking the entire project.
- **Keep existing paths.** With Bash readers enabled, supported tools can read archived FASTQ directly.

## Quick start

Linux x86-64. Review the installer before running it. It checks the binary’s SHA-256.

```bash
curl -fsSL https://welyt.github.io/biopack/install.sh -o install.sh
bash install.sh
export PATH="$HOME/.local/bin:$PATH"
```

Archive a project, verify it against the originals and restore one sample directory.

```bash
biopack pack project/ --self-contained -o project.bp -t 8
biopack verify project.bp --against project/ -t 8
biopack unpack project.bp -p S002 -o restored/ -t 8
```

Replace `S002` with your sample directory name. Keep the originals until you’ve tested recovery.

[Compare compression tools](https://welyt.github.io/biopack/index-en.html#data) ·
[Batch workflows and recovery](https://welyt.github.io/biopack/lifecycle-en.html#views) ·
[Release notes](https://github.com/welyt/biopack/releases)

## License and support

[Apache 2.0](LICENSE) · [Issues](https://github.com/welyt/biopack/issues) ·
[Deployment support](mailto:weliuyuting@qq.com)
