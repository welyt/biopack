# BioPack · Lossless FASTQ and BAM compression

**34.14× compression on paired WGS FASTQ with a reference.** BioPack kept every read name, base, quality score and mate in order. Pack and verify on your own Linux machines, with no data upload.

[Install](#install) · [Estimate savings](https://welyt.github.io/biopack-releases/index-en.html#estimate) · [Request a commercial quote](https://welyt.github.io/biopack-releases/index-en.html#commercial) · [简体中文](README.zh-CN.md)

## WGS results

| Archive | Compression | When to use it |
|---|---:|---|
| FASTQ with a reference | **34.14×** | Your team maintains a shared reference and can retain it for recovery. |
| FASTQ without a reference | **14.96×** | You need a self-contained archive for transfer or long-term storage. |
| BAM with a reference | **4.42×** | You already have alignments and want to preserve headers and records. |

BioPack 3.0 project measurements on one WGS library. Both FASTQ ratios use the same uncompressed paired reads. The BAM ratio uses the original BAM from a subset of that library. Shared references and indexes are excluded. Results vary by library.

**Recovery was verified.** Both restored FASTQ mates matched the original SHA-256, byte count and record count after decompression. The decoded BAM matched byte for byte. Rebuilt gzip and BGZF containers may differ.

Start with one representative pair of files. [Check the results](https://welyt.github.io/biopack-releases/wgs-en.html) or [download the Linux package](https://github.com/welyt/biopack-releases/releases/latest).

## Install

Linux x86-64 · glibc 2.34+ · No sudo required

```bash
curl -fsSL https://welyt.github.io/biopack-releases/install.sh | bash
```

The [installer](https://github.com/welyt/biopack-releases/blob/main/docs/install.sh) checks the archive and its contents with SHA-256, installs the CLI and its helpers, and prints the version. It leaves your shell configuration unchanged.

If your shell cannot find `biopack`, run `export PATH="$HOME/.local/bin:$PATH"` or use `~/.local/bin/biopack` directly.

## Archive paired reads

Run in the directory containing your FASTQ files. Use the same mate order for verification.

```bash
biopack pack -t 8 -l 1 -b 32 --size-first R1.fastq.gz R2.fastq.gz -o sample.bp
biopack verify -t 8 --against R1.fastq.gz --against R2.fastq.gz sample.bp
biopack unpack -t 8 --raw -o restored sample.bp
```

Keep the originals until you verify a separate restore. BioPack preserves decompressed content. Rebuilt gzip and BGZF containers may differ. Keep the decoder and any exact references needed for recovery.

<details>
<summary>Manual installation, dependencies and scope</summary>

Download the [Linux archive](https://github.com/welyt/biopack-releases/releases/download/v3.0.0/biopack-3.0.0-linux-x86_64.tar.gz) and [SHA256SUMS](https://github.com/welyt/biopack-releases/releases/download/v3.0.0/SHA256SUMS) into an empty directory. Run the following in Bash.

```bash
sha256sum -c SHA256SUMS &&
tar -xzf biopack-3.0.0-linux-x86_64.tar.gz &&
cd biopack-3.0.0-linux-x86_64 &&
sha256sum --quiet -c SHA256SUMS &&
export PATH="$PWD/bin:$PATH"
```

Runtime libraries include libstdc++, libgcc_s, libz and libzstd. This build excludes mounts, S3, encryption and exact BAM container recovery. GitHub's automatic source archives contain the website and documentation.

</details>

## Licensing

**Academic research and teaching** are free. Download directly.

**Planning a rollout?** [Request a quote](mailto:weliuyuting@qq.com?subject=BioPack%20commercial%20license%20request) at weliuyuting@qq.com for a separate commercial agreement. Tell us which formats you store, where BioPack would run and what you need to verify before migration. No sample files needed.

BioPack 3.0.0 remains available under [Apache 2.0](LICENSE), including commercial use without a license fee.

[Report an issue](https://github.com/welyt/biopack-releases/issues) with your version, OS and sanitized steps. Never share sequencing data, credentials or identifying paths.
