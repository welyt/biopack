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

**Keep your analysis paths.** Ordinary packing leaves the source in place. For a read-only view, pause access and run `./biopack pack raw/ --view -o reads.bp`.

```bash
bwa mem -t 8 ref.fa raw/R1.fastq.gz raw/R2.fastq.gz
```

[Tool support](https://welyt.github.io/biopack/lifecycle-en.html#run) · Use configured interactive Bash. Tools refresh at the next prompt after PATH changes. Scripts and absolute tool paths can bypass reader functions.

## <img src="docs/shield.svg" width="38" height="38" align="absmiddle" alt=""> Can I recover everything, even years later?

**For analysis, every read is preserved.** Both FASTQ mates and the BAM matched byte for byte after decompression.

**Verify before freeing space.** Views retain originals by default. Roll back with `./biopack unpack reads.bp --restore`. Verify an independent backup before retiring originals.

**For long-term storage, restore offline.** Include the [standalone reader](https://welyt.github.io/biopack/lifecycle-en.html#handoff) with the archive and keep the exact reference when required.

## Quick start

Linux x86-64. [Download biopack](https://github.com/welyt/biopack/releases/latest/download/biopack) and check its SHA-256. The first command, including --help, --version or a batch job, attempts to install to ~/.local/bin and add one line to ~/.bashrc before continuing. Open a new Bash terminal afterwards. An interactive launch without arguments opens a configured shell immediately. Check setup with `biopack doctor` and remove with `biopack --uninstall`. If an upgrade requires archive verification, help and version queries keep the old reader in place. Launch the new binary without arguments to finish.

```bash
chmod u+x biopack && ./biopack
```

Try a WGS pair, verify the archive and restore into a new directory.

```bash
./biopack pack R1.fastq.gz R2.fastq.gz --self-contained -l 1 -b 32 -o wgs.bp -t 8
./biopack verify wgs.bp --against R1.fastq.gz --against R2.fastq.gz -t 8
./biopack unpack wgs.bp -o restored/ -t 8
```

Run `./biopack pack project/ --view --slurm` to schedule samples on a cluster. [Concurrency and reference requirements](https://welyt.github.io/biopack/lifecycle-en.html#cluster)

[Compare compression tools](https://welyt.github.io/biopack/index-en.html#data) · [WGS test](https://welyt.github.io/biopack/wgs-en.html) · [Batch workflows and recovery](https://welyt.github.io/biopack/lifecycle-en.html#views) · [Release notes](https://github.com/welyt/biopack/releases)

## License and support
Noncommercial research and teaching are free. Business trials require written approval. Production use by businesses requires a commercial license. Existing archives can always be verified and restored free of charge. Earlier licenses remain in effect.

[Commercial licensing](mailto:weliuyuting@qq.com) · [Issues](https://github.com/welyt/biopack/issues) · [License](LICENSE)
