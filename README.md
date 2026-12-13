# BioPack 3.0.0 · Linux x86-64

[下载最新版 / Latest release](https://github.com/welyt/biopack-releases/releases/latest) ·
[实测与存储估算](https://welyt.github.io/biopack-releases/) ·
[Benchmarks & calculator](https://welyt.github.io/biopack-releases/index-en.html)

本地无损归档双端 FASTQ、FASTQ.gz 和 BAM。数据留在自己的计算环境。
下载 Releases 中的 Linux 压缩包和 SHA256SUMS。GitHub 自动生成的
Source code 只有公开文档和网页，无法编译程序。

Archive paired FASTQ, FASTQ.gz and BAM locally. Download the Linux asset and
SHA256SUMS under Releases. GitHub's automatic source archives contain the
documentation site only. No account or upload is needed to run BioPack.

## 学术与商业 / Licensing

**学术免费** · 教学和学术研究可直接下载，无需申请。

**商业付费** · 如需单独签订商业授权或服务协议，请通过
[邮件申请](mailto:weliuyuting@qq.com?subject=BioPack%20商业授权申请)，
说明单位、用途、部署规模和期限，费用与范围通过邮件确认。

**Academic** · Free for teaching and research. Download directly.

**Commercial** · [Request a paid agreement](mailto:weliuyuting@qq.com?subject=BioPack%20commercial%20license%20request)
with your organization, use case, deployment size and preferred term.

联系邮箱 / Email · **weliuyuting@qq.com**

请勿附带测序数据或敏感信息。Do not send sequencing data or sensitive details.

已发布的 3.0.0 仍适用 Apache 2.0，按该许可商用无需另付授权费。
Version 3.0.0 remains available under Apache 2.0, including commercial use
without a license fee.

## 安装 / Install

Linux x86-64 · glibc ≥ 2.34 · libstdc++ · libgcc_s · libz · libzstd.
在空目录中运行。Run in an empty directory with Bash.

```bash
(
  set -e
  base=https://github.com/welyt/biopack-releases/releases/download/v3.0.0
  curl -fLO "$base/biopack-3.0.0-linux-x86_64.tar.gz"
  curl -fLO "$base/SHA256SUMS"
  sha256sum -c SHA256SUMS
  tar -xzf biopack-3.0.0-linux-x86_64.tar.gz
  cd biopack-3.0.0-linux-x86_64
  sha256sum --quiet -c SHA256SUMS
  bin/biopack --version
) && export PATH="$PWD/biopack-3.0.0-linux-x86_64/bin:$PATH"
```

## 双端示例 / Paired reads

切换到输入目录，替换为自己的文件名。Use your own filenames in the input directory.
Keep both mates in the same order during verification.

```bash
biopack pack -t 8 -l 1 -b 32 --size-first R1.fastq.gz R2.fastq.gz -o sample.bp
biopack verify -t 8 --against R1.fastq.gz --against R2.fastq.gz sample.bp
biopack unpack -t 8 --raw -o restored sample.bp
```

## 恢复与版本范围 / Recovery and scope

- 对照解压后的 FASTQ 和 BAM 数据验证，原 gzip 或 BGZF 容器字节可能变化。
  Compare decompressed content. Original gzip and BGZF bytes may differ.
- 保留原始文件直至独立恢复验证通过。有参归档请一并保留精确参考和解码程序。
  Keep originals until you verify a separate restore. Retain the decoder and
  any exact reference resources used for packing.
- 此公开命令行包不含透明挂载、S3、加密或 BAM 容器逐字节恢复组件。
  Mounts, S3, encryption and exact BAM container recovery are outside this build,
  even where shared CLI help lists related options.
- 网页数据来自项目 3.0 评测。不同文库需单独测试。
  Project benchmarks describe the measured 3.0 runs. Test your own workload.

[反馈问题 / Report an issue](https://github.com/welyt/biopack-releases/issues)
请仅提供版本、系统和脱敏的复现步骤。Never post sequencing data, credentials or
identifying paths. See LICENSE and the package's third-party notices.
