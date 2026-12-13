# BioPack · FASTQ 与 BAM 无损压缩

**WGS 双端 FASTQ 有参压缩实测 34.14×。** 读名、碱基、质量值和双端顺序完整保留。在自己的 Linux 服务器上完成归档和校验，测序数据无需上传。

[一键安装](#一键安装) · [估算存储收益](https://welyt.github.io/biopack-releases/#estimate) · [申请商业报价](https://welyt.github.io/biopack-releases/#commercial) · [English](README.md)

## WGS 实测

| 归档方式 | 压缩倍数 | 适用场景 |
|---|---:|---|
| 有参 FASTQ | **34.14×** | 团队统一管理参考，恢复时能提供匹配版本。 |
| 无参 FASTQ | **14.96×** | 跨团队交付或长期保存，恢复无需外部参考。 |
| 有参 BAM | **4.42×** | 已完成比对，需要保留 BAM 头部和全部记录。 |

以上为 BioPack 3.0 在同一 WGS 文库上的实测。两项 FASTQ 均按同一批双端原文计算，BAM 按该文库派生子集的原 BAM 文件计算。均不计外部参考与索引，其他文库的结果可能不同。

**完整恢复已核验。** 双端 FASTQ 解压后的 SHA-256、字节数、记录数逐端一致，BAM 解压后的内容逐字节一致。重建的 gzip 或 BGZF 容器字节可能变化。

建议先用一组有代表性的双端文件验证。[查看实测说明](https://welyt.github.io/biopack-releases/wgs.html) · [下载 Linux 版](https://github.com/welyt/biopack-releases/releases/latest)

## 一键安装

适用于 Linux x86-64，要求 glibc 2.34 或更高版本，无需 sudo。

```bash
curl -fsSL https://welyt.github.io/biopack-releases/install.sh | bash
```

[安装脚本](https://github.com/welyt/biopack-releases/blob/main/docs/install.sh)会校验压缩包和包内文件的 SHA-256，安装主程序和配套工具，最后显示版本号。脚本不会修改 shell 配置。

如果终端找不到 `biopack`，运行 `export PATH="$HOME/.local/bin:$PATH"`，也可直接使用 `~/.local/bin/biopack`。

## 双端 FASTQ 示例

在输入文件所在目录运行，按实际文件名替换 R1 和 R2，校验时保持顺序一致。

```bash
biopack pack -t 8 -l 1 -b 32 --size-first R1.fastq.gz R2.fastq.gz -o sample.bp
biopack verify -t 8 --against R1.fastq.gz --against R2.fastq.gz sample.bp
biopack unpack -t 8 --raw -o restored sample.bp
```

请保留原件，直到独立恢复并校验通过。无损以解压后的内容为准，重新生成的 gzip 或 BGZF 容器字节可能变化。有参归档请保留解码程序和恢复所需的精确参考。

<details>
<summary>手动安装、依赖和版本范围</summary>

将 [Linux 安装包](https://github.com/welyt/biopack-releases/releases/download/v3.0.0/biopack-3.0.0-linux-x86_64.tar.gz) 和 [SHA256SUMS](https://github.com/welyt/biopack-releases/releases/download/v3.0.0/SHA256SUMS) 下载到同一空目录，在 Bash 中运行以下命令。

```bash
sha256sum -c SHA256SUMS &&
tar -xzf biopack-3.0.0-linux-x86_64.tar.gz &&
cd biopack-3.0.0-linux-x86_64 &&
sha256sum --quiet -c SHA256SUMS &&
export PATH="$PWD/bin:$PATH"
```

运行依赖包括 libstdc++、libgcc_s、libz 和 libzstd。公开版不含透明挂载、S3、加密或 BAM 容器逐字节恢复组件。GitHub 自动生成的源码包只含网页和文档。

</details>

## 授权

**学术免费**。教学和学术研究直接下载，无需申请。

**计划批量部署？** 如需另签付费商业授权或服务协议，请[邮件询价](mailto:weliuyuting@qq.com?subject=BioPack%20商业授权申请)。向 weliuyuting@qq.com 说明文件格式、部署环境和迁移验收要求即可，无需发送样本。

已发布的 3.0.0 仍适用 [Apache 2.0](LICENSE)，按该许可商用无需另付授权费。

[反馈问题](https://github.com/welyt/biopack-releases/issues)时请提供版本、系统和脱敏的复现步骤。请勿发送测序数据、密钥或敏感路径。
